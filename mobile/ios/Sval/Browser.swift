// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation
import Observation
import SwiftUI
import UIKit
import WebKit

/// The tabs this device has open as live pages, and which one is in front.
/// A tab of the tree is a row; a page is made for it when it is first shown.
/// A page is let go as the desktop lets a tab go (main spec §10.7): when iOS
/// warns that memory is short, every page but the one in front, and three
/// hours after the user left a workspace, its pages. A page let go keeps its
/// back and forward history and scroll position, put back when the tab is
/// next shown, as Firefox for iOS keeps them
/// (`TabManager.offloadBackgroundWebViews`).
///
/// A page that would lose something by going stays, as the desktop keeps
/// it: one the user typed into, one playing sound, and one using the camera
/// or microphone.
@MainActor
@Observable
final class Browser {
    private(set) var currentTabId: String? {
        didSet {
            refreshBar()
            if currentTabId != oldValue { model.feeds?.noteShown(currentTabId) }
        }
    }
    /// The workspace the tab list shows. It follows the tab in front.
    private(set) var workspaceId: String? {
        didSet {
            refreshBar()
            if (oldValue.map(model.isPrivate) ?? false) != inPrivate {
                pauseOtherSide()
                if !inPrivate { downloads.hidePrivatePreview() }
            }
            // The private session's Workspace is never saved.
            guard !(workspaceId.map(model.isPrivate) ?? false) else { return }
            UserDefaults.standard.set(workspaceId, forKey: Self.workspaceKey)
        }
    }
    private(set) var canGoBack = false
    private(set) var canGoForward = false
    private(set) var loading = false
    /// How far the page in front has loaded, from 0 to 1.
    private(set) var progress = 0.0
    /// The failed load that left the page in front empty.
    private(set) var loadFailure: Page.LoadFailure?
    /// The bar's fold, which follows the page in front as it scrolls.
    let fold = BarFold()

    @ObservationIgnored var pages: [String: Page] = [:] {
        didSet {
            if Set(oldValue.keys) != Set(pages.keys) { pagesChanged += 1 }
            if pages.contains(where: { oldValue[$0.key] !== $0.value }) { pagesMade += 1 }
        }
    }
    /// Counts the pages made, a tab's page made again included, so a view
    /// of the page in front's Markup follows the page it shows.
    private(set) var pagesMade = 0
    /// Counts the pages made and let go, so the window and a split's panes
    /// take up a page made after they last drew: the tab in front's and a
    /// split's panes', at launch, are made once they have drawn without
    /// them.
    var pagesChanged = 0
    /// The saved state of each tab's and pin's page, and the address it was
    /// at, by page key.
    @ObservationIgnored let offloaded: PageStates
    @ObservationIgnored let model: AppModel
    @ObservationIgnored let blocker: ContentBlocker
    /// The files the pages download.
    let downloads = Downloads()
    @ObservationIgnored let audio = BackgroundAudio()
    @ObservationIgnored private var observers: [NSObjectProtocol] = []
    /// When the user left each workspace they have left, by id.
    @ObservationIgnored private var leftAt: [String: Date] = [:]

    /// How long after the user leaves a workspace its pages are let go
    /// (`HIDDEN_WORKSPACE_UNLOAD_MS` on the desktop).
    static let hiddenWorkspaceUnload: TimeInterval = 3 * 60 * 60

    private static let currentKey = "currentTab"
    private static let workspaceKey = "currentWorkspace"
    private static let usedKey = "tabsUsed"

    /// When each tab was last brought to the front, for the Launcher's
    /// recent tabs.
    @ObservationIgnored private var usedAt: [String: Double] =
        UserDefaults.standard.dictionary(forKey: usedKey) as? [String: Double] ?? [:]

    // MARK: Private session

    /// The WebKit store of each jar the pages use.
    @ObservationIgnored let stores = WebStores()

    #if DEBUG
    /// Loads `html` into a tab's page, for the privacy check alone.
    func loadForCheck(_ id: String, html: String, base: URL) {
        model.row(id).flatMap { page(for: $0) }?.view.loadHTMLString(html, baseURL: base)
    }
    #endif

    /// The Workspace last shown outside the private session, as saved.
    var savedWorkspace: String? { UserDefaults.standard.string(forKey: Self.workspaceKey) }

    /// Whether the private session is in front with no tab open, which
    /// shows the private home.
    var onPrivateHome: Bool {
        currentTabId == nil && workspaceId.map(model.isPrivate) == true
    }

    /// Whether the private session's Workspace is the one shown.
    var inPrivate: Bool { workspaceId.map(model.isPrivate) ?? false }
    /// The side of the private boundary shown, which a change asked for
    /// from the bar or a sheet over it is on.
    var side: Side { Side(isPrivate: inPrivate) }

    /// Pauses the media of every page on the other side of the private
    /// session from the Workspace shown. Private and other Workspaces never
    /// share media, its controls or its sound, either way. Every page is
    /// paused, as media a page's frames don't report plays as well.
    private func pauseOtherSide() {
        let other = pages.filter { $0.value.isPrivate != inPrivate }
        for (id, page) in other {
            page.view.pauseAllMediaPlayback(completionHandler: nil)
            if page.playing || media[id] != nil {
                page.view.evaluateJavaScript(MediaInfo.holdScript, in: nil, in: .defaultClient)
            }
        }
        mediaLog("\(inPrivate ? "entered" : "left") the private session, \(other.count) page(s) of the other side paused",
                 privateOnly: true)
    }

    /// Pauses every private page's media and holds it suspended until Sval
    /// is in front again, so iOS's Now Playing and lock screen get nothing
    /// of it. A suspended page's media is never theirs
    /// (`HTMLMediaElement::isNowPlayingEligible`), whatever its script
    /// does. It is muted as well, and held as a pause from Sval's controls
    /// holds it, once Sval is back, until the user next taps in the page.
    /// Its Picture in Picture and fullscreen end, which would show it
    /// outside Sval.
    private func pausePrivateMedia() {
        let held = pages.filter { $0.value.isPrivate }
        guard !held.isEmpty else { return }
        for (id, page) in held {
            page.view.closeAllMediaPresentations(completionHandler: nil)
            page.suspend(.privacy)
            if page.playing || media[id] != nil {
                page.view.evaluateJavaScript(MediaInfo.holdScript, in: nil, in: .defaultClient)
            }
            page.runInMediaFrames(MediaInfo.muteForPrivacy)
        }
        mediaLog("Sval lost focus, \(held.count) private page(s) paused, suspended and muted", privateOnly: true)
    }

    /// Unmutes what `pausePrivateMedia` muted, and lifts its suspension.
    private func unmutePrivateMedia() {
        for page in pages.values where page.isPrivate {
            page.runInMediaFrames(MediaInfo.unmuteAfterPrivacy)
            page.lift([.privacy])
        }
    }

    /// Whether the tab in front is a private tab.
    var privateInFront: Bool { currentTabId.map(model.isPrivate) ?? false }

    /// Closes the private session's pages and drops its store, so nothing
    /// of the session stays, even in memory, and goes back to the user's
    /// Workspaces. Every private page closes, told by the page itself: a
    /// window a private page opened has a page before it has a tab.
    func endPrivateSession(_ ids: Set<String>) {
        for id in ids.union(pages.filter { $0.value.isPrivate }.keys) {
            pages.removeValue(forKey: id)?.close()
            model.reader.pageLoaded(id)
            windowsOpening[id] = nil
            openers[id] = nil
            offloaded.forget(id)
            downloads.forget(tab: id)
            visits[id] = nil
            usedAt[id] = nil
            frontTabs[id] = nil
            splitFocus[id] = nil
            splitSlots[id] = nil
            lastVisit[id] = nil
            visitTransition[id] = nil
            restoring.remove(id)
        }
        frontTabs = frontTabs.filter { !ids.contains($0.value) }
        downloads.endPrivateSession()
        stores.endPrivateSession()
        CertificateExceptions.shared.forget { $0 == .privateSession }
        PageZoom.endSession()
        DesktopSite.endSession()
        let wasPrivate = currentTabId.map(ids.contains) ?? false || workspaceId.map(ids.contains) ?? false
        if wasPrivate {
            // Read first: showing no Workspace clears it.
            let home = savedWorkspace.flatMap { model.row($0)?.id } ?? model.workspaces.first?.id
            currentTabId = nil
            workspaceId = nil
            if let home {
                showWorkspace(home)
            }
        }
    }

    /// A window a page asked for, whose page is made before its tab:
    /// WebKit takes the new page at once, and the tab waits for a web
    /// address, since the phone writes no other into the tree. `adding`
    /// while the tab's edit runs. Until then it closes with its opener
    /// (`reconcile`).
    struct OpeningWindow {
        let parent: String
        let opener: String
        /// The opener's side, which its window's tab takes.
        let side: Side
        var adding = false
    }
    private(set) var windowsOpening: [String: OpeningWindow] = [:]
    /// The tab each page-opened window came from, which comes back to the
    /// front when the page closes its window.
    private(set) var openers: [String: String] = [:]

    /// Opens a link with a target, or a script's `window.open`, in a new
    /// tab right after its opener (`addWindowTab`). WebKit requires the
    /// page made with the configuration it passes
    /// (`UIDelegate::UIClient::createNewPage`), which keeps the opener's session and its `window.opener`, so a
    /// sign-in window can hand its result back. The window's page is in
    /// `store`, its opener's jar, until its tab is in the tree, and is made
    /// again in the jar of its tab's Workspace if that is another
    /// (`keepInJars`).
    func openWindow(from opener: String, store: PageStore, configuration: WKWebViewConfiguration,
                    for action: WKNavigationAction) -> WKWebView? {
        // A phone number or mail link that asks for a new tab goes to its
        // app, and no tab opens.
        if let outside = Page.outside(action.request.url, action.navigationType, in: configuration) {
            if case .open(let url) = outside { Page.handOff(url) }
            return nil
        }
        if keepsInTab(action, opener: opener), let page = pages[opener] {
            page.view.load(action.request)
            return nil
        }
        guard let workspace = model.workspace(of: opener) ?? Self.pinParts(opener)?.workspace,
              let parent = model.newTabWorkspace(from: workspace) else { return nil }
        // The opener's store says its side: a window a private page opens
        // is private, whatever the tree holds.
        let side = Side(isPrivate: store.jar == .privateSession)
        let id = UUID().uuidString.lowercased()
        guard let page = makePage(id, side: side, address: nil, opens: nil, pin: false, store: store,
                                  configuration: configuration) else { return nil }
        windowsOpening[id] = OpeningWindow(parent: parent, opener: opener, side: side)
        openers[id] = opener
        Diagnostics.log("tabs: a page opened a window")
        // A window opened on a blank page gets its tab once a script sends
        // it to a web address (`navigated`).
        if let url = action.request.url, AppModel.opensHere(url.absoluteString) {
            addWindowTab(id, url: url)
        }
        return page.view
    }

    /// Whether a page's link that asks for a new tab loads in its own tab,
    /// under Keep links in this tab (`SvalKeepLinks.sys.mjs`): the tab's
    /// page has the rule on, the link is in the page itself, and the page
    /// and the address are of one site. A frame's link opens its tab, as on
    /// the desktop, since loading here would navigate the page from a frame. A link or a form, without a modifier key,
    /// as the desktop keeps one. WebKit doesn't say whether a script's
    /// `window.open` keeps its window, so the app keeps none.
    private func keepsInTab(_ action: WKNavigationAction, opener: String) -> Bool {
        guard action.navigationType == .linkActivated || action.navigationType == .formSubmitted,
              action.sourceFrame.isMainFrame,
              action.withoutModifierKeys,
              let top = pages[opener]?.view.url?.host(),
              let url = action.request.url, let scheme = url.scheme?.lowercased(),
              ["http", "https"].contains(scheme),
              let site = SiteRules.site(of: top),
              SiteRules.site(of: url.host() ?? "") == site
        else { return false }
        return model.siteRules(private: model.isPrivate(opener)).keepLinks(on: top)
    }

    /// Adds the tab of a window a page opened right after its opener, in
    /// the opener's group. A pin has no place in the tree, and another
    /// device's Workspace takes no new tabs here, so a tab opened from
    /// either goes at the end of the Workspace `openWindow` chose.
    private func addWindowTab(_ id: String, url: URL) {
        guard var opening = windowsOpening[id] else { return }
        opening.adding = true
        windowsOpening[id] = opening
        Task {
            let beside = model.workspace(of: opening.opener) == opening.parent ? model.placeBeside(opening.opener) : nil
            let place = beside ?? AppModel.Place(parent: opening.parent,
                                                 previous: model.children(of: opening.parent).last?.id)
            let added = await model.addTab(to: place.parent, url: url, side: opening.side, after: place.previous,
                                           before: place.next, id: id)
            windowsOpening[id] = nil
            guard added != nil else {
                closePage(id)
                return
            }
            select(id)
        }
    }

    /// Closes the tab of a window its page closed, with `window.close`,
    /// and brings back the tab that opened it.
    func closeWindow(_ id: String) {
        let opener = openers.removeValue(forKey: id)
        guard windowsOpening.removeValue(forKey: id) == nil, let row = model.row(id) else {
            closePage(id)
            return
        }
        Task {
            _ = await close(row)
            if let opener, model.row(opener) != nil { select(opener) }
        }
    }

    /// Lets go of a tab's page ahead of the tab, which `reconcile` would
    /// close only after the edit that removes it.
    func closePage(_ id: String) {
        pages.removeValue(forKey: id)?.close()
        borrowed[id] = nil
    }

    /// Pins a tab: its page becomes the pin's, and it leaves the tree
    /// (pins spec §8.1). A tab in front stays in front as the pin.
    func pin(_ row: OutlineRow, url: URL) async {
        let page = currentTabId == row.id ? currentPage()?.url ?? url : url
        guard let guid = await model.pinTab(url: page, title: row.title) else { return }
        handOver(row, toPin: guid)
        let front = currentTabId == row.id
        _ = await model.closeTab(row)
        if front, let pin = workspaceId.flatMap({ model.pinsByWorkspace[$0] })?.first(where: { $0.guid == guid }) {
            selectPin(pin)
        }
    }

    /// The room the open bar covers at the page's foot: upright, the 48pt
    /// capsules above their foot; sideways, the 44pt capsules above theirs.
    static let barRoom: Double = BarShape.standard.address + BarShape.foot
    static let sidewaysBarRoom: Double = RowMetrics.target + BarShape.sidewaysFoot
    /// The room the folded pill covers, its foot on the open bar's.
    static let foldedBarRoom: Double = BarShape.pill.height + BarShape.foot
    /// The space a page's foot keeps above the bar's capsules, so the
    /// page's edge never rests on their tops. A page's room at its foot is
    /// the bar's room and this space.
    static let pageGap = 16.0
    /// The gap between the bar's top and a strip, card or indicator shown
    /// over the page just above it.
    static let overBarGap = 8.0

    /// When each tab was last brought to the front on this phone.
    var usedAtSnapshot: [String: Double] { usedAt }

    /// The tabs most recently brought to the front on this phone, newest
    /// first, across every Workspace: the empty Launcher's list
    /// (`recentTabs`, `RECENT_TABS`). A tab never brought to the front here
    /// was never used here, so it is no recent tab.
    func recentTabs() -> [OutlineRow] {
        model.rows
            .filter { $0.kind == .tab && $0.id != currentTabId && Self.openable($0) != nil }
            // The private session and the user's Workspaces never see each
            // other's tabs.
            .filter { model.isPrivate($0.id) == inPrivate }
            .compactMap { row in usedAt[row.id].map { (row, $0) } }
            .sorted { $0.1 > $1.1 }
            .prefix(6)
            .map(\.0)
    }
    private static let frontKey = "frontTabs"

    /// The tab each Workspace last had in front, so switching back to a
    /// Workspace returns to it.
    @ObservationIgnored var frontTabs: [String: String] =
        UserDefaults.standard.dictionary(forKey: frontKey) as? [String: String] ?? [:]

    /// The wait before the tab in front counts as used, which syncs as a
    /// touch (idle-tab archive spec §4.1): the desktop's `USE_DWELL_MS`, so
    /// a tab passed on the way to another counts for nothing.
    private static let useDwell: Duration = .milliseconds(2500)
    @ObservationIgnored private var useTimer: Task<Void, Never>?

    private static let splitFocusKey = "splitFocus"

    /// The pane each split last had in focus, by split id. It is this
    /// phone's own view of the split, never synced.
    @ObservationIgnored private var splitFocus: [String: String] =
        UserDefaults.standard.dictionary(forKey: splitFocusKey) as? [String: String] ?? [:]

    /// The pane of `split` in focus: the tab in front when it is one of
    /// `panes`, else the one last focused, else the first.
    func focusedPane(of split: String, among panes: [String]) -> String? {
        if let current = currentTabId, panes.contains(current) { return current }
        if let last = splitFocus[split], panes.contains(last) { return last }
        return panes.first
    }

    /// The split in front, as this phone shows it: two of its panes at
    /// once, in screen order (12b). A split of more than four shows the
    /// run of up to four holding the focused pane (split-view spec §5.1).
    struct SplitInFront: Equatable {
        let split: OutlineRow
        let run: [OutlineRow]
        let slots: [String]
        let focused: String

        static func == (a: Self, b: Self) -> Bool {
            a.split.id == b.split.id && a.run.map(\.id) == b.run.map(\.id) && a.slots == b.slots && a.focused == b.focused
                && a.split.name == b.split.name && a.split.shares == b.split.shares
        }
    }

    /// How far the tray has slid the focused pane, in points, while it is
    /// dragged, and the pane coming in beside it (12d).
    var paneSlide: CGFloat = 0
    var paneSlideTarget: String?
    /// The focused slot's width, which a slide is measured against.
    @ObservationIgnored var focusedSlotWidth: CGFloat = 390

    /// The pane a step from the focused one in split order, skipping the
    /// pane in the other slot: what the tray's ‹ and › and a swipe bring.
    func paneStep(_ direction: Int) -> String? {
        guard let split = splitInFront else { return nil }
        let other = split.slots.first { $0 != split.focused }
        var at = split.run.firstIndex { $0.id == split.focused } ?? 0
        while true {
            at += direction
            guard split.run.indices.contains(at) else { return nil }
            if split.run[at].id != other { return split.run[at].id }
        }
    }

    /// The two panes each split shows, by split id: this phone's own view,
    /// never synced, so any two panes can show together (12d). They're
    /// drawn in the split's order (`splitInFront`).
    private var splitSlots: [String: [String]] = [:]

    var splitInFront: SplitInFront? {
        guard let id = currentTabId, let (split, run) = splitRun(of: id) else { return nil }
        let slots = splitSlots[split.id] ?? []
        guard slots.count == 2, slots.contains(id), slots.allSatisfy({ slot in run.contains { $0.id == slot } }) else {
            return SplitInFront(split: split, run: run, slots: Self.pair(for: id, in: run), focused: id)
        }
        // Which two panes show is this phone's; their order is the tree's,
        // so Move Pane Up and Down, here or on another device, swap them.
        let ordered = slots.sorted { a, b in
            (run.firstIndex { $0.id == a } ?? 0) < (run.firstIndex { $0.id == b } ?? 0)
        }
        return SplitInFront(split: split, run: run, slots: ordered, focused: id)
    }

    /// Whether tab `id` is in front of the user: the tab in front, a pane
    /// shown beside it, or one in Picture in Picture or a call. Another
    /// device's close never takes such a tab.
    func isInFront(_ id: String) -> Bool {
        if id == currentTabId || splitInFront?.slots.contains(id) == true { return true }
        guard let page = pages[id] else { return false }
        return page.inPictureInPicture || page.view.cameraCaptureState != .none
            || page.view.microphoneCaptureState != .none
    }

    /// The split tab `id` is a pane of, and its run of panes, when that run
    /// holds two or more.
    private func splitRun(of id: String) -> (OutlineRow, [OutlineRow])? {
        guard let parent = model.row(id)?.parentId, let split = model.row(parent), split.kind == .split else { return nil }
        let panes = model.children(of: split.id).filter { $0.kind == .tab }
        guard let run = splitRuns(panes).first(where: { $0.contains { $0.id == id } }), run.count >= 2 else { return nil }
        return (split, run)
    }

    /// A pane and its neighbour, in split order: the next pane, or the one
    /// before the last.
    private static func pair(for id: String, in run: [OutlineRow]) -> [String] {
        let at = run.firstIndex { $0.id == id } ?? 0
        return at + 1 < run.count ? [id, run[at + 1].id] : [run[at - 1].id, id]
    }

    /// Puts pane `id` in the split's focused slot, keeping the other slot's
    /// pane, so the tray moves only the focused pane (12d).
    private func placeInSlot(_ id: String, replacing previous: String?) {
        guard let (split, run) = splitRun(of: id) else { return }
        var slots = (splitSlots[split.id] ?? []).filter { slot in run.contains { $0.id == slot } }
        if slots.contains(id), slots.count == 2 { return }
        if slots.count == 2, let previous, let at = slots.firstIndex(of: previous) {
            slots[at] = id
        } else {
            slots = Self.pair(for: id, in: run)
        }
        splitSlots[split.id] = slots
        Diagnostics.log("splits: panes \(slots.compactMap { slot in run.firstIndex { $0.id == slot }.map { $0 + 1 } }) of \(run.count) in view")
    }

    /// The page of a pane the split shows, if it is loaded
    /// (`makeShownPages`). It reads `pagesChanged`, so a pane drawn before
    /// its page was made draws again once it is.
    func paneView(_ id: String) -> WKWebView? {
        _ = pagesChanged
        return pages[id]?.view
    }

    /// Whether a tab's page is loaded on this phone.
    func hasPage(_ id: String) -> Bool { pages[id] != nil }

    init(model: AppModel, blocker made: ContentBlocker, states: PageStates) {
        self.model = model
        blocker = made
        offloaded = states
        currentTabId = UserDefaults.standard.string(forKey: Self.currentKey)
        workspaceId = UserDefaults.standard.string(forKey: Self.workspaceKey)
        downloads.inPrivate = { [weak self] in self?.inPrivate ?? false }
        blocker.onChange = { [weak self] in
            guard let self else { return }
            for page in pages.values { page.useRules(blocker.rules) }
            if reloadWhenRulesChange {
                reloadWhenRulesChange = false
                reload()
                Diagnostics.log("page: reloaded under the new blocking rules")
            }
        }
        // A site's icon is fetched under the blocking its page loads under:
        // the lists where the site's protections are on (`installRules`).
        SiteIcons.shared.blocking = { [weak self] page in
            guard let self, let host = page.host(),
                  SiteRules(settings: model.settings).protectionsOn(for: host) else { return nil }
            return blocker.requests
        }
        // A private page's media stops as Sval loses focus, so iOS's Now
        // Playing never holds it while Sval isn't in front.
        audio.pages = { [weak self] in
            guard let self, keepPlaying else { return [] }
            // Lifting WebKit's suspension in the background would lift
            // Sval's own too.
            let shown = pages.values.filter { !$0.isPrivate && $0.suspensions.isEmpty }
            return stagedPages().compactMap { view in
                shown.first { $0.view === view }.map { (view: view, playing: $0.playing) }
            }
        }
        // While the private session is in front, its home with no tab
        // included, the screen is covered before iOS takes the app
        // switcher's snapshot, which it saves to disk.
        for name in [UIApplication.willResignActiveNotification, UIApplication.didEnterBackgroundNotification] {
            observers.append(NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated {
                    self?.saveLiveStates(on: name == UIApplication.willResignActiveNotification ? "losing focus" : "the background")
                    if let front = self?.currentTabId { self?.takePreview(front) }
                    if self?.inPrivate == true { PrivacyCover.show() }
                    if name == UIApplication.willResignActiveNotification {
                        self?.pausePrivateMedia()
                        self?.mediaLog("Sval lost focus")
                    } else {
                        self?.backgroundAt = .now
                        self?.mediaLog("Sval went to the background")
                        // The tab in front's paused media may sleep now.
                        if self?.media.isEmpty == false { self?.startMediaChecks() }
                    }
                }
            })
        }
        observers.append(NotificationCenter.default.addObserver(
            forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.backgroundAt = nil
                self?.makeShownPages()
                PrivacyCover.hide()
                self?.unmutePrivateMedia()
                self?.mediaLog("Sval in front again")
            }
        })
        watchWindow()
        #if DEBUG
        Diagnostics.log("page states: \(offloaded.countOnDisk()) on disk at launch")
        #endif
        observers.append(NotificationCenter.default.addObserver(
            forName: UIApplication.didReceiveMemoryWarningNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                Task { await self.offload(self.pages.keys.filter { $0 != self.currentTabId }, why: "memory warning") }
            }
        })
        refreshBar()
    }

    /// Stops answering the app's notifications (`AppModel.stopObserving`).
    func stopObserving() {
        observers.forEach(NotificationCenter.default.removeObserver)
        observers = []
        audio.stopObserving()
    }

    /// Lets go of the pages of the workspaces the user left three hours ago
    /// or more. Called on each pass.
    func offloadHiddenWorkspaces() async {
        let current = workspaceId
        let now = Date.now
        let due = pages.keys.filter { id in
            guard let workspace = model.workspace(of: id) ?? Self.pinParts(id)?.workspace, workspace != current,
                  let left = leftAt[workspace] else { return false }
            return now.timeIntervalSince(left) >= Self.hiddenWorkspaceUnload
        }
        if !due.isEmpty {
            await offload(due, why: "hidden workspace")
        }
    }

    /// The most tabs' and pins' pages kept loaded. Each holds its document, scripts
    /// and pictures in memory, and iOS ends an app that holds too much.
    /// Ten covers a split's two panes, tabs playing behind, and the few a
    /// person moves between; a page let go loads again from its saved
    /// state when its tab is shown.
    static let livePages = 10

    /// Lets go of the pages of the tabs and pins least recently in front,
    /// past `livePages`. A pin's page comes back from its state where it
    /// was, its saved page kept (`pinPage`), since selecting a loaded pin
    /// never moves it (pins spec §5).
    private func trimPages() async {
        let over = Self.pastLimit(Array(pages.keys),
                                  counts: { self.model.row($0)?.kind == .tab || self.pin(for: $0) != nil },
                                  usedAt: { self.usedAt[$0] ?? self.pinUsedAt[$0] ?? 0 })
        guard !over.isEmpty else { return }
        await offload(over, why: "past the limit of live pages")
    }

    /// Of the pages `ids`, those `counts` takes that are past `livePages`,
    /// least recently in front first.
    static func pastLimit(_ ids: [String], counts: (String) -> Bool, usedAt: (String) -> Double) -> [String] {
        let counted = ids.filter(counts)
        guard counted.count > livePages else { return [] }
        return Array(counted.sorted { usedAt($0) < usedAt($1) }.dropLast(livePages))
    }

    /// When each pin's page was last brought to the front, by page key.
    /// `usedAt` keeps the tree's tabs alone, for the Launcher.
    @ObservationIgnored private var pinUsedAt: [String: Double] = [:]

    /// Lets go of the pages of `ids`, keeping each one's state, except those
    /// that would lose something by going.
    private func offload(_ ids: [String], why: String) async {
        // A page on screen is never let go: the pane beside the tab in
        // front and the pages kept behind it show too, and one let go
        // would load again as soon as the view asked for it.
        let shown = Set(stagedIds() + (splitInFront?.slots ?? []))
        var released = 0
        for id in ids where id != currentTabId && !shown.contains(id) {
            // A stopped tab's media is out of the user's hearing, whatever
            // its page says: a muted start that never loads plays for good.
            guard let page = pages[id], await !page.mustStay(countingMedia: !stopped.contains(id)) else { continue }
            Diagnostics.log("tabs: a page let go: \(why)")
            pages.removeValue(forKey: id)
            if let kept = page.keptState { keepOffloaded(id, kept, from: page) }
            page.close()
            media[id] = nil
            held[id] = nil
            stopped.remove(id)
            released += 1
            await wakeAtOriginal(id)
        }
        Diagnostics.log("tabs: \(why), let go of \(released) of \(ids.count) page(s)")
        makeShownPages()
    }

    /// Keeps the state of `id`'s page let go, taken from `page`. A private
    /// tab's page is told by the session's ids or, once its tab has left
    /// them, by the page.
    func keepOffloaded(_ id: String, _ saved: PageStates.Saved, from page: Page? = nil) {
        offloaded.keep(id, saved, isTab: model.row(id)?.kind == .tab,
                       isPrivate: model.isPrivate(id) || page?.isPrivate == true)
    }

    /// Tab `id`'s history as its live page holds it, or else as it was
    /// kept when its page was let go.
    func keptHistory(_ id: String) -> PageStates.Saved? {
        pages[id]?.keptState ?? offloaded.saved(id)
    }

    /// Returns once every page state written so far is on disk.
    func statesWritten() async {
        await withCheckedContinuation { done in offloaded.whenWritten { done.resume() } }
    }

    /// What became of a live page's state asked to be written.
    private enum Saving { case written, unchanged, notATab, isPrivate, empty }

    /// Writes the state of tab `id`'s live page to disk, where it outlives
    /// the app.
    @discardableResult
    private func saveState(_ id: String) -> Saving {
        guard let page = pages[id], model.row(id)?.kind == .tab else { return .notATab }
        let isPrivate = model.isPrivate(id) || page.isPrivate
        if isPrivate { return .isPrivate }
        guard let kept = page.keptState else { return .empty }
        return offloaded.save(id, kept, isTab: true, isPrivate: isPrivate) ? .written : .unchanged
    }

    /// Writes every live tab page's state as the app loses focus and as it
    /// goes to the background. Apple's guidance is to save user data on
    /// deactivation ("Preparing your UI to run in the background"): an app
    /// that runs in the background, as Sval does for audio, is generally
    /// not told when the user quits it (`applicationWillTerminate(_:)`), and
    /// iOS ends a suspended app without a word. The states go to disk off
    /// the main thread, under a background task
    /// (`beginBackgroundTask(withName:expirationHandler:)`) that keeps iOS
    /// from suspending the app before they land.
    private func saveLiveStates(on why: String) {
        let application = UIApplication.shared
        let task = BackgroundTask()
        task.id = application.beginBackgroundTask(withName: "Save the tabs' history") { task.end() }
        var counts: [Saving: Int] = [:]
        for id in pages.keys { counts[saveState(id), default: 0] += 1 }
        offloaded.whenWritten { task.end() }
        #if DEBUG
        Diagnostics.log("page states: on \(why), \(counts[.written] ?? 0) of \(pages.count) live pages written, \(counts[.unchanged] ?? 0) unchanged, \(counts[.isPrivate] ?? 0) private, \(counts[.empty] ?? 0) with nothing shown, \(counts[.notATab] ?? 0) pins or windows")
        #endif
    }

    /// The pages whose pictures `PagePreviews` keeps, by page key: the
    /// tree's tabs, for the grid and the tab scrub, and each Workspace's
    /// pins, for the scrub.
    static func pictured(_ rows: [OutlineRow], pins: [String: [PinRow]]) -> Set<String> {
        var keys = Set(rows.lazy.filter { $0.kind == .tab }.map(\.id))
        for (workspace, rows) in pins {
            for pin in rows where pin.kind == "favorite" { keys.insert(pinKey(pin.guid, in: workspace)) }
        }
        return keys
    }

    /// Takes the picture of `id`'s page, if it's a tab of the tree or a
    /// shown pin with a page here.
    func takePreview(_ id: String) {
        guard model.row(id)?.kind == .tab || pin(for: id) != nil, let page = pages[id] else { return }
        PagePreviews.shared.take(id, from: page.view, isPrivate: model.isPrivate(id))
    }

    /// The link each new tab was opened with, by its id, whose Markup
    /// Notes go to its page when it is made.
    @ObservationIgnored var carriedMarkup: [String: URL] = [:]

    /// Reads every live page's Markup Notes again, after the notes or
    /// Markup's settings changed.
    func markupChanged() async {
        for page in pages.values { await page.markup.reload() }
    }

    /// The Markup Notes of the page in front.
    var currentMarkup: PageMarkup? {
        _ = pagesMade
        return pages[currentTabId ?? ""]?.markup
    }

    /// The page for the tab in front, if it is loaded (`makeShownPages`).
    func currentPage() -> WKWebView? {
        pages[currentTabId ?? ""]?.view
    }

    /// Brings tab `id` to the front. The bar opens, unless `openingBar` is
    /// false, as for a Workspace swipe, whose bar that slid in stays as it
    /// is folded.
    func select(_ id: String, openingBar: Bool = true) {
        if id != currentTabId, !media.isEmpty || pages.values.contains(where: { $0.inPictureInPicture }) {
            mediaLog("tab \(Self.tag(id)) to the front, from \(Self.tag(currentTabId))")
        }
        let leaving = currentTabId.flatMap { $0 == id ? nil : pages[$0] }
        // Coming back to a stopped tab, its media counts again.
        if id != currentTabId { stopped.remove(id) }
        if let left = currentTabId, left != id { takePreview(left) }
        placeInSlot(id, replacing: currentTabId)
        let moved = id != currentTabId
        if moved, let left = currentTabId { media[left]?.leftFront = .now }
        media[id]?.leftFront = nil
        currentTabId = id
        let kept = pages[id] == nil ? offloaded.saved(id)?.address : nil
        // The tab that left the front may sleep, and the one in front may not.
        if moved, !media.isEmpty { startMediaChecks() }
        makeShownPages()
        if let page = pages[id] {
            audio.returned(page.view)
            if page.ended, let pin = pin(for: id), let saved = pin.url.flatMap(URL.init(string:)) {
                // A pin's page that went returns to its saved address, as
                // one Sval unloads after a long idle does (pins spec §5).
                Diagnostics.log("pins: a pin whose page ended is back at its saved address")
                page.returnToSaved(saved)
            } else if page.ended {
                Diagnostics.log("tabs: a tab whose page ended is loading again")
                page.reloadIfEnded(fallback: model.row(id).flatMap(Self.openable))
            }
        }
        // What a private tab is, or that one was in front, is never saved.
        let keeps = !model.isPrivate(id)
        if keeps { UserDefaults.standard.set(id, forKey: Self.currentKey) }
        if let split = model.row(id)?.parentId, model.row(split)?.kind == .split {
            splitFocus[split] = id
            UserDefaults.standard.set(splitFocus.filter { !model.isPrivate($0.key) }, forKey: Self.splitFocusKey)
        }
        usedAt[id] = Date.now.timeIntervalSince1970
        if pin(for: id) != nil { pinUsedAt[id] = usedAt[id] }
        let tabs = Set(model.rows.lazy.filter { $0.kind == .tab }.map(\.id))
        usedAt = usedAt.filter { tabs.contains($0.key) }
        UserDefaults.standard.set(usedAt.filter { !model.isPrivate($0.key) }, forKey: Self.usedKey)
        if openingBar { fold.open() } else { fold.endRun() }
        if let workspace = model.workspace(of: id) ?? Self.pinParts(id)?.workspace {
            enter(workspace, showing: id)
        }
        if moved { pickUp(id, kept: kept) }
        useTimer?.cancel()
        useTimer = Task { [weak self] in
            try? await Task.sleep(for: Self.useDwell)
            guard let self, !Task.isCancelled, currentTabId == id,
                  UIApplication.shared.applicationState == .active else { return }
            await model.markUsed(id, side: side)
        }
        refreshState()
        Task { await trimPages() }
    }

    /// Makes `workspace` the one shown, with `id`, a tab or pin in it, as
    /// its tab in front.
    private func enter(_ workspace: String, showing id: String) {
        frontTabs[workspace] = id
        UserDefaults.standard.set(frontTabs.filter { !model.isPrivate($0.key) }, forKey: Self.frontKey)
        if let previous = workspaceId, previous != workspace { leftAt[previous] = .now }
        workspaceId = workspace
        leftAt[workspace] = nil
    }

    /// Shows Workspace `id` with the tab it last had in front, or its first
    /// tab, or nothing when it has none. The bar opens unless `openingBar`
    /// is false (`select`).
    func showWorkspace(_ id: String, openingBar: Bool = true) {
        guard id != workspaceId else { return }
        if let tab = frontTab(of: id) {
            select(tab, openingBar: openingBar)
            return
        }
        if let previous = workspaceId {
            leftAt[previous] = .now
        }
        currentTabId = nil
        UserDefaults.standard.removeObject(forKey: Self.currentKey)
        workspaceId = id
        if openingBar { fold.open() } else { fold.endRun() }
        refreshState()
    }

    /// The tab or pin `showWorkspace` brings to the front of Workspace
    /// `id`: the one it last had there, or its first tab.
    func frontTab(of id: String) -> String? {
        if let front = frontTabs[id], pin(for: front) != nil { return front }
        let tabs = model.tabs(in: id)
        return (frontTabs[id].flatMap { front in tabs.first { $0.id == front } } ?? tabs.first)?.id
    }

    /// Makes the page Workspace `id` would bring to the front, as
    /// `makeShownPages` does, so a swipe toward it slides in a page that
    /// is already loading. One the swipe leaves unshown goes at the next
    /// `trimPages`, as the least recently in front.
    func makeSwipePage(of id: String) {
        guard let tab = frontTab(of: id), pages[tab] == nil, splitRun(of: tab) == nil else { return }
        if let pin = pin(for: tab) {
            _ = pinPage(tab, pin)
        } else if let row = model.row(tab) {
            _ = page(for: row)
        }
    }

    /// The loaded page Workspace `id` would show, for a swipe to slide in.
    /// A split shows panes of its own, and a page already in the window,
    /// playing behind or in a pane, stays where it is.
    func swipePage(of id: String) -> WKWebView? {
        guard let tab = frontTab(of: id), splitRun(of: tab) == nil,
              let page = pages[tab], !page.ended else { return nil }
        return page.view.superview == nil || page.view.superview is IncomingHost ? page.view : nil
    }

    /// Opens `url` in the tab in front, or in a new tab when there is none.
    /// A pin keeps its site: another site opens in a new tab
    /// (`SvalLauncherEnter.whereToLoad`). `side` is the side the address
    /// came from, and a page or Workspace on the other side never takes it.
    func open(_ url: URL, side: Side, transition: UInt32 = HistoryPage.link) async {
        // History and Favorites carry other devices' addresses, and the
        // phone opens the web alone (`openable`).
        guard AppModel.opensHere(url.absoluteString) else { return }
        if let id = currentTabId, let rules = pages[id]?.pinRules, let host = url.host(),
           (SiteRules.site(of: host) ?? host) != rules.site, let workspace = Self.pinParts(id)?.workspace {
            await openNewTab(url, in: workspace, side: side, transition: transition)
            return
        }
        if let id = currentTabId, let page = pages[id] {
            guard page.isPrivate == (side == .private) else {
                Diagnostics.log("tabs: an address from the other side of the private boundary was refused")
                return
            }
            visitTransition[id] = transition
            model.places.use(id, at: .now)
            page.load(url)
        } else if let parent = workspaceId ?? model.workspaces.first?.id {
            await openNewTab(url, in: parent, side: side, transition: transition)
        }
    }

    /// Opens the user's own new tab at the end of the Workspace's top level,
    /// where the desktop files a tab that no other tab's page opened
    /// (`SvalTabs`' `#newTabParent`).
    /// `side` is the side the address came from, and `workspace` must be on
    /// it.
    @discardableResult
    func openNewTab(_ url: URL, in workspace: String, side: Side, transition: UInt32 = HistoryPage.link) async -> Bool {
        guard AppModel.opensHere(url.absoluteString) else { return false }
        let last = model.children(of: workspace).last?.id
        // A link's Markup Notes stay out of the tab's address in the tree,
        // which syncs, and go to its page when it is made.
        let split = MarkupLink.split(url)
        guard let id = await model.addTab(to: workspace, url: split?.address ?? url, side: side, after: last) else { return false }
        if split != nil { carriedMarkup[id] = url }
        visitTransition[id] = transition
        Diagnostics.log("tabs: a new tab at the end of its Workspace, \(model.children(of: workspace).count) at the top level")
        select(id)
        return true
    }

    /// Go to Original Page: tab `id` loads `url`, the address its feed lists
    /// it at. A page let go forgets the state it was let go in, so the tab
    /// makes its page afresh at `url` (feeds spec §1.3).
    func goToOriginal(_ id: String, url: URL) async {
        guard AppModel.opensHere(url.absoluteString), let row = model.row(id) else { return }
        if let page = pages[id] {
            visitTransition[id] = HistoryPage.link
            page.load(url)
            return
        }
        offloaded.forget(id)
        await model.edit(Self.originalPageOp(id, name: row.name, url: url), side: model.side(of: row))
    }

    /// What puts item tab `id` back at the address its feed lists it at: a
    /// `local` tab, as the feed files it, with no history of the other
    /// pages, which a page let go no longer holds.
    nonisolated static func originalPageOp(_ id: String, name: String, url: URL) -> [String: Any] {
        ["kind": "setContent", "id": id, "name": name, "url": url.absoluteString, "local": true]
    }

    /// Brings tab `id` to the front at `url`, as another device handed it
    /// over. A page let go is made afresh at `url`. A handed-over address
    /// is the user's, and never loads in a private page.
    func show(_ id: String, at url: URL, title: String) async {
        if let page = pages[id] {
            guard !page.isPrivate else { return }
            if page.view.url != url {
                visitTransition[id] = HistoryPage.link
                page.load(url)
            }
        } else if let row = model.row(id), row.url != url.absoluteString {
            offloaded.forget(id)
            let name = title.isEmpty ? url.absoluteString : title
            await model.edit(AppModel.content(row, name: name, url: url.absoluteString), side: .shared)
        }
        select(id)
    }

    /// A feed's item whose page was let go while it showed another page
    /// loads its own page the next time it's shown, as on the desktop
    /// (feeds spec §1.3).
    func wakeAtOriginal(_ id: String) async {
        guard pages[id] == nil, let original = model.feeds?.originalPage(of: id) else { return }
        await goToOriginal(id, url: original)
    }

    /// Open in New Tab on a feed's item: an ordinary tab at the item's
    /// address right after the feed, in front, the item left in its feed
    /// (feeds spec §1.3).
    func openItemInNewTab(_ item: OutlineRow) async {
        guard let place = model.placeBeside(item.id), let url = item.url.flatMap(URL.init(string:)) else { return }
        if let id = await model.addTab(to: place.parent, url: url, side: model.side(of: item), after: place.previous,
                                       before: place.next, name: item.name) {
            select(id)
        }
    }

    /// Rows closed or deleted on this phone, a tab, a split or a group:
    /// what puts them back, each tab among them with its page's back and
    /// forward history. The tree keeps nothing of a closed row (engine rule
    /// 5), so these are this phone's alone, as Firefox's recently closed
    /// tabs are each device's own.
    struct Closed: Identifiable {
        let id = UUID()
        let rows: AppModel.Closed
        /// The history of each tab among the rows, by the tab's id.
        let histories: [String: ClosedHistory]
        /// The tab that comes to the front once the rows are back.
        let front: String?

        /// The row that closed, which holds the rest.
        var row: OutlineRow { rows.rows[0] }
    }

    /// A closed tab's history: its page's state and the addresses of the
    /// state's Back and Forward lists. Every copy of the entry, the Undo a
    /// close shows among them, holds the one history, so a page deleted
    /// from history leaves the entry wherever it is held.
    final class ClosedHistory {
        private(set) var state: Any?
        private(set) var pages: [String]
        /// The jar of the page the state was taken from.
        let jar: PageJar

        init(_ kept: PageStates.Saved?) {
            state = kept?.state
            pages = kept?.pages ?? []
            jar = kept?.jar ?? .shared
        }

        /// Whether the history or `current`, the address the tab showed,
        /// holds a page `holds` accepts; one that does forgets its state.
        func forget(holding holds: ([String]) -> Bool, current: String?) -> Bool {
            guard holds(pages + [current].compactMap { $0 }) else { return false }
            state = nil
            pages = []
            return true
        }
    }

    /// What closed here that an Undo or the Launcher may still put back,
    /// newest first, as many of each kind as `recentlyClosedLimit`.
    private(set) var closed: [Closed] = []
    static let recentlyClosedLimit = 10

    /// The tabs closed here, newest first.
    var recentlyClosed: [Closed] {
        closed.filter { $0.row.kind == .tab }
    }

    /// Keeps `entries`, newest first, ahead of what closed before them.
    /// An entry from the private session is never kept: its names and
    /// addresses would outlive the session.
    private func keep(_ entries: [Closed]) {
        let entries = entries.filter { !$0.rows.wasPrivate }
        var kept: [NodeKind: Int] = [:]
        closed = (entries + closed).filter { entry in
            kept[entry.row.kind, default: 0] += 1
            return kept[entry.row.kind, default: 0] <= Self.recentlyClosedLimit
        }
    }

    /// Forgets the history of each closed tab, in a closed split or a
    /// deleted group too, whose history, or the page it showed, holds a
    /// page `holds` accepts, as the desktop forgets the closed tabs that
    /// hold a page deleted from history. An Undo still showing reopens the
    /// tab with no history. Returns how many entries held one.
    func forgetClosed(holding holds: ([String]) -> Bool) -> Int {
        let held = closed.filter { entry in
            // Each tab is asked, so every history that holds the page
            // forgets it.
            entry.rows.rows.map { row in
                entry.histories[row.id]?.forget(holding: holds, current: row.url) == true
            }.contains(true)
        }
        // The Launcher lists a closed tab by the page it showed. A split
        // or group stays, so a later delete reaches its other tabs.
        closed.removeAll { entry in entry.row.kind == .tab && held.contains { $0.id == entry.id } }
        return held.count
    }

    /// A group deleted on this phone.
    struct DeletedGroup {
        let deleted: AppModel.DeletedGroup
        /// What puts it back when its contents went with it and Undo may
        /// (`AppModel.DeletedGroup.undoable`).
        let closed: Closed?
    }

    /// Deletes a group, its contents with it or kept, and returns what puts
    /// it back, or nil when it wasn't deleted. A private tab keeps no
    /// history, as `close` keeps none.
    func deleteGroup(_ group: OutlineRow, keepingContents: Bool) async -> DeletedGroup? {
        let tabs = keepingContents || model.isPrivate(group.id) ? []
            : model.rows.filter { $0.kind == .tab && model.isInside($0.id, group.id) }
        let histories = Dictionary(tabs.map { ($0.id, ClosedHistory(keptHistory($0.id))) },
                                   uniquingKeysWith: { first, _ in first })
        guard let deleted = await model.deleteGroup(group, keepingContents: keepingContents) else { return nil }
        guard !keepingContents, deleted.undoable, !deleted.wasPrivate else {
            return DeletedGroup(deleted: deleted, closed: nil)
        }
        let entry = Closed(rows: deleted.closed, histories: histories, front: nil)
        keep([entry])
        return DeletedGroup(deleted: deleted, closed: entry)
    }

    /// Puts a deleted group back where it was: what was deleted with it as
    /// `reopen` puts closed rows back, or the contents it kept moved back
    /// into it.
    func restore(_ entry: DeletedGroup) async {
        if let closed = entry.closed { return await reopen(closed) }
        if !(await model.restore(entry.deleted)) {
            Diagnostics.log("groups: a deleted group could not come back")
        }
    }

    /// Closes a tab, keeping what reopens it. Returns the entry, or nil when
    /// the tab didn't close or was private: nothing reopens a private tab,
    /// which would otherwise outlive its session.
    @discardableResult
    func close(_ row: OutlineRow) async -> Closed? {
        await close([row])?.first
    }

    /// Closes the tabs among `rows` as one write, keeping what reopens
    /// each. Returns the entries in tree order, with none for a private
    /// tab, or nil when the tabs didn't close.
    func close(_ rows: [OutlineRow]) async -> [Closed]? {
        let tabs = model.outermost(rows.filter { $0.kind == .tab })
        // Asked before the close, which drops the tabs from the private
        // session's ids.
        let entries = zip(tabs, model.closedPlaces(of: tabs)).compactMap { row, place in
            model.isPrivate(row.id) ? nil : Closed(
                rows: AppModel.Closed(rows: [row], place: place, workspace: model.workspace(of: row.id)),
                histories: [row.id: ClosedHistory(keptHistory(row.id))], front: row.id)
        }
        guard await model.closeTabs(tabs) else { return nil }
        for tab in tabs { offloaded.forget(tab.id) }
        keep(entries.filter { Self.openable($0.row) != nil }.reversed())
        return entries
    }

    /// Closes a split and every pane, keeping what reopens it, its focused
    /// pane in front. Returns the entry, or nil when the split didn't close
    /// or was private, as `close` does.
    func closeSplit(_ split: OutlineRow) async -> Closed? {
        guard !model.isPrivate(split.id) else {
            _ = await model.closeSplit(split)
            return nil
        }
        let panes = model.children(of: split.id).filter { $0.kind == .tab }
        let entry = Closed(
            rows: AppModel.Closed(rows: [split] + panes, place: model.place(of: split),
                                  workspace: model.workspace(of: split.id)),
            histories: Dictionary(panes.map { ($0.id, ClosedHistory(keptHistory($0.id))) },
                                  uniquingKeysWith: { first, _ in first }),
            front: focusedPane(of: split.id, among: panes.map(\.id)))
        guard await model.closeSplit(split) else { return nil }
        keep([entry])
        return entry
    }

    /// Puts closed rows back where they were, each tab with its history,
    /// and brings its tab to the front.
    func reopen(_ entry: Closed) async {
        await reopen([entry])
    }

    /// Puts rows closed together back where they were, as one write, each
    /// tab with its history, and brings the first entry's tab to the front.
    func reopen(_ entries: [Closed]) async {
        let asked = Set(entries.map(\.id))
        closed.removeAll { asked.contains($0.id) }
        let ids = Set(await model.putBack(entries.map(\.rows)))
        let back = entries.filter { ids.contains($0.row.id) }
        guard let first = back.first else {
            Diagnostics.log("closed: closed rows could not go back")
            return
        }
        var kept = 0
        for entry in back {
            for row in entry.rows.rows {
                guard let history = entry.histories[row.id], let state = history.state else { continue }
                keepOffloaded(row.id, PageStates.Saved(state: state, address: row.url, pages: history.pages,
                                                       jar: history.jar))
                kept += 1
            }
        }
        Diagnostics.log("closed: \(back.count) of \(entries.count) closed row(s) went back, \(kept) with history")
        if let front = first.front, model.row(front) != nil { select(front) }
    }

    /// Lets go of the pages of tabs that are gone, and moves off the tab in
    /// front if it went: to the tab before it in its workspace, or the first.
    func reconcile() {
        let tabs = Set(model.rows.filter { $0.kind == .tab }.map(\.id))
        // A pin's page lasts while the pin shows in its Workspace; unpinned,
        // deleted or limited elsewhere, it closes (pins spec §13).
        let listed = { (id: String) in tabs.contains(id) || self.pin(for: id) != nil }
        // A window a page opened lasts without a tab only while its opener
        // does: nothing else would ever let its page go. One whose tab is
        // being added has reached a web address.
        func lasts(_ id: String) -> Bool {
            guard let opening = windowsOpening[id] else { return listed(id) }
            return opening.adding || lasts(opening.opener)
        }
        windowsOpening = windowsOpening.filter { lasts($0.key) }
        let live = { (id: String) in listed(id) || self.windowsOpening[id] != nil }
        for id in pages.keys where !live(id) {
            pages.removeValue(forKey: id)?.close()
        }
        // Observed state is set only when something went, so a pass that
        // closed nothing redraws nothing.
        if media.keys.contains(where: { !live($0) }) { media = media.filter { live($0.key) } }
        if mediaRefused.keys.contains(where: { !live($0) }) { mediaRefused = mediaRefused.filter { live($0.key) } }
        if askClosed.contains(where: { !live($0) }) { askClosed = askClosed.filter(live) }
        held = held.filter { live($0.key) }
        stopped = stopped.filter(live)
        offloaded.keep(live: live, onDisk: { tabs.contains($0) }, tabs: tabs.count)
        visitTransition = visitTransition.filter { live($0.key) }
        restoring = restoring.filter(live)
        lastVisit = lastVisit.filter { live($0.key) }
        pinUsedAt = pinUsedAt.filter { live($0.key) }
        // Kept by Workspace or split: each goes with its row.
        let exists = { (id: String) in self.model.row(id) != nil }
        frontTabs = frontTabs.filter { exists($0.key) }
        leftAt = leftAt.filter { exists($0.key) }
        splitFocus = splitFocus.filter { exists($0.key) }
        if splitSlots.keys.contains(where: { !exists($0) }) { splitSlots = splitSlots.filter { exists($0.key) } }
        visits = visits.filter { live($0.key) }
        openers = openers.filter { live($0.key) }
        // A closed tab reopens under its own id (`AppModel.putBack`), and
        // `forgetPages` reaches only the tabs in the tree.
        borrowed = borrowed.filter { live($0.key) }
        steppingBorrowed = steppingBorrowed.filter(live)
        model.translation.keep(live)
        model.reader.keep(live)
        // The launch shows this phone's own Workspace once the tree holds
        // it. A tab put in front before then would get a page the launch
        // leaves behind.
        guard model.opened else { return }
        if let id = currentTabId, live(id) {
            // A move, its Undo or another device can put the tab in front
            // in another Workspace, and the Workspace shown goes with it.
            if let workspace = model.workspace(of: id), workspace != workspaceId { enter(workspace, showing: id) }
            makeShownPages()
            // A tab whose failure covers its page names the page once it
            // is a split's pane (`showsFailure`).
            if pages[id]?.address != currentURL { refreshState() }
            return
        }
        // An empty Workspace stays shown, empty, for as long as it exists,
        // the private session's included, which `workspaces` leaves out.
        let shown = workspaceId.flatMap { id in model.row(id)?.kind == .workspace ? id : nil }
            ?? model.workspaces.first?.id
        if let next = nextTab(in: shown) {
            select(next)
        } else {
            currentTabId = nil
            UserDefaults.standard.removeObject(forKey: Self.currentKey)
            workspaceId = shown
            refreshState()
        }
    }

    /// The tab or pin that comes to the front of Workspace `id` once the
    /// one in front has gone: the one last in front there on this phone, or
    /// the first tab where none has been.
    private func nextTab(in id: String?) -> String? {
        guard let id else { return nil }
        let tabs = model.tabs(in: id).map(\.id)
        let pins = (model.pinsByWorkspace[id] ?? []).map { Self.pinKey($0.guid, in: id) }
        let used = (tabs + pins).compactMap { key in (usedAt[key] ?? pinUsedAt[key]).map { (key, $0) } }
        return used.max { $0.1 < $1.1 }?.0 ?? tabs.first
    }

    /// Whether the page in front reloads once the blocking rules next change,
    /// after a change that rebuilds them.
    @ObservationIgnored var reloadWhenRulesChange = false

    /// The address of the page in front, as of the last `refreshState`,
    /// which every change of the page's address reaches.
    private(set) var currentURL: URL?

    /// The tab in front as Handoff offers it to the user's other devices, or
    /// nil for a private tab and where no web page is in front.
    @ObservationIgnored private(set) var handoff: TabHandoff? {
        didSet { if handoff != oldValue { offerHandoff() } }
    }
    @ObservationIgnored private var offered: NSUserActivity?

    /// Offers `handoff` in place of what was offered before. Sval calls it
    /// each time it comes to the front as well, where iOS may have made
    /// another app's activity current.
    func offerHandoff() {
        offered?.invalidate()
        offered = handoff?.activity()
        offered?.delegate = handoffKeeper
        offered?.becomeCurrent()
        notePlace()
    }

    /// Holds the offered activity's delegate, which the activity holds
    /// weakly. Each activity gets one of its own, so the last one's link
    /// never reaches it.
    @ObservationIgnored private var keeper: TabHandoff.Keeper?
    private var handoffKeeper: TabHandoff.Keeper {
        let keeper = TabHandoff.Keeper()
        self.keeper = keeper
        return keeper
    }
    @ObservationIgnored private var placing: Task<Void, Never>?

    /// Reads where the page in front is read once it has been still for a
    /// moment, and offers that with the tab.
    func notePlace() {
        placing?.cancel()
        guard let tab = handoff else { return }
        placing = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(400))
            guard !Task.isCancelled, let self, let view = currentPage(),
                  let place = await MarkupScript.place(in: view), !Task.isCancelled
            else { return }
            if let activity = offered, let keeper {
                keeper.keep(tab.link(at: place), for: activity)
            }
            // The user's computers hear of it too, over direct sync.
            if let id = tab.id, let url = view.url { model.sendPlace(tab: id, url: url, place) }
        }
    }

    @ObservationIgnored private var pickingUp: Task<Void, Never>?

    /// Takes tab `id`, which the user has just come to, to where a computer
    /// read it since the user last used it here, and says so with Go Back
    /// (direct sync spec §6.2 and §6.3): to the page read there first, when
    /// the tab is at another. `kept` is the address of the saved state the
    /// tab's page was made from.
    private func pickUp(_ id: String, kept: String?) {
        guard let place = model.placeComing(to: id) else { return }
        pickingUp?.cancel()
        pickingUp = Task { [weak self] in
            guard let self, let page = pages[id] else { return }
            let view = page.view
            let had = kept ?? view.url?.absoluteString ?? model.row(id)?.url ?? ""
            let turns = DirectPlace.page(had) != place.page
            // A page made for a tab another device moved is loading the
            // tree's address already.
            let opening = kept == nil ? had : model.row(id)?.url ?? had
            let left = view.backForwardList.currentItem
            if DirectPlace.page(opening) != place.page {
                guard AppModel.opensHere(place.url), let url = URL(string: place.url) else { return }
                if await page.mustStay() {
                    Diagnostics.log("places: tab \(Self.tag(id)) stays on its page, which something would be lost with")
                    return
                }
                guard !Task.isCancelled, currentTabId == id, pages[id] === page else { return }
                Diagnostics.log("places: tab \(Self.tag(id)) goes to the page a computer read")
                page.load(url)
            }
            // The page may still be loading, and one that redirects never
            // shows the place's address.
            var shown: MarkupScript.Gone?
            for _ in 0..<300 where shown == nil {
                guard !Task.isCancelled, currentTabId == id, pages[id] === page else { return }
                let item = view.backForwardList.currentItem
                let landed = !view.isLoading && item != nil && (!turns || item !== left)
                shown = await MarkupScript.go(to: place, anywhere: landed, in: view)
                if shown == nil { try? await Task.sleep(for: .milliseconds(100)) }
            }
            guard !Task.isCancelled, currentTabId == id, let gone = shown else { return }
            Diagnostics.log("places: tab \(Self.tag(id)) scrolled \(gone.exact ? "to" : "near") a computer's place")
            let name = model.deviceName(place.device) ?? "another device"
            model.toasts.show(Toast(
                text: "Scrolled \(gone.exact ? "to" : "near") where you left off on \(name)",
                icon: "crosslink",
                undo: { [weak view] in
                    guard let view else { return }
                    if turns, view.canGoBack {
                        view.goBack()
                    } else {
                        Task { await MarkupScript.back(in: view) }
                    }
                },
                action: "Go Back"))
        }
    }

    /// What the bar shows, set only when it changes, so the bar redraws for
    /// what it shows alone. Every change of what it is worked out from
    /// calls `refreshBar` in the same turn: this type's own state as it is
    /// set, or by `select`, which places a split's panes; the page's in
    /// `refreshState`; and the model's settings, tree, pins and private
    /// session as they are set. An observation of those inputs would tell
    /// of a change before the new value is in place, and the facts would
    /// land a turn after the views that read the model directly.
    private(set) var bar = BarFacts()

    func refreshBar() {
        handoff = TabHandoff(self, model)
        let facts = BarFacts(self, model)
        guard facts != bar else { return }
        bar = facts
        Signposts.bar.emitEvent("facts")
    }

    /// The title of the page in front, kept as it changes so the bar
    /// follows it.
    private(set) var currentTitle: String?

    func goBack() { step(-1) }
    func goForward() { step(1) }

    private func step(_ offset: Int) {
        guard let id = currentTabId, let view = pages[id]?.view else { return }
        if offset < 0, let page = pages[id], page.failureCoversPage {
            page.uncover()
            return
        }
        pages[id]?.lift([.hold])
        let list = view.backForwardList
        Diagnostics.log("nav: step \(offset) with \(list.backList.count) back, \(list.forwardList.count) forward")
        if stepBorrowed(id, view, by: offset) {
            refreshState()
            return
        }
        if offset < 0, view.canGoBack { view.goBack() }
        if offset > 0, view.canGoForward { view.goForward() }
    }
    /// Clear Browsing Data: every site's cookies, storage and cache in the
    /// stores every tab but a private one uses, the sites' icons, the tabs'
    /// pictures and the tabs' saved page states. The tree, history and
    /// settings stay, and so does the private session, whose store is its
    /// own. A page still open keeps its history, and writes its state again
    /// as it next settles or the app leaves the front.
    func clearBrowsingData() async {
        await WebStores.clearAll()
        CertificateExceptions.shared.forget { $0 != .privateSession }
        SiteIcons.shared.forgetAll()
        PagePreviews.shared.forgetSaved()
        model.translation.forgetOffers()
        offloaded.forgetAll(keeping: model.isPrivate)
        Diagnostics.log("settings: browsing data cleared")
        if !privateInFront { reload() }
    }

    /// The page in front's zoom, from the site menu's zoom row.
    var currentZoom: Double {
        Double(currentPage()?.pageZoom ?? 1)
    }

    /// Zooms the page in front to `level`, and keeps it for its host.
    func setZoom(_ level: Double) {
        guard let view = currentPage(), let host = view.url?.host() else { return }
        view.pageZoom = level
        PageZoom.set(level, for: host, isPrivate: privateInFront)
    }

    /// Asks for the desktop version of the front page's site from here on,
    /// or its usual one, and loads the page again to take it.
    func setDesktopSite(_ on: Bool, for host: String) {
        DesktopSite.set(on, for: host, isPrivate: privateInFront)
        reload()
    }

    /// Loads the page in front again.
    func reload() { pages[currentTabId ?? ""]?.reload() }
    func openAnyway() { pages[currentTabId ?? ""]?.openAnyway() }
    func stopLoading() { pages[currentTabId ?? ""]?.stop() }

    /// Each tab's media, for tabs that have played.
    var media: [String: TabMedia] = [:] {
        didSet { refreshBar() }
    }
    /// Tabs whose media the user stopped. Their pages load again, and a
    /// player can start itself on the new page, as YouTube's does, so
    /// their reports are set aside until the user plays it with a tap or
    /// from Sval, or comes back to the tab.
    @ObservationIgnored var stopped: Set<String> = []
    /// Pages kept in the window until a given time: one played from the bar
    /// while it starts. A page out of the window has its media paused by
    /// WebKit.
    @ObservationIgnored var held: [String: Date] = [:]
    /// Moves on as each media deadline passes, so what depends on time
    /// redraws.
    var mediaClock = 0 {
        didSet { refreshBar() }
    }
    @ObservationIgnored var mediaLoop: Task<Void, Never>?

    /// Whether media keeps playing after the user leaves its tab or the app.
    /// This iPhone's own choice: the desktop has no such setting. Off, a
    /// tab left is let out of the window, where WebKit pauses its media,
    /// and so is every page when the app leaves the foreground.
    var keepPlaying: Bool = UserDefaults.standard.object(forKey: keepPlayingKey) as? Bool ?? true {
        didSet {
            UserDefaults.standard.set(keepPlaying, forKey: Self.keepPlayingKey)
            refreshBar()
            mediaLog("Keep playing turned \(keepPlaying ? "on" : "off")")
        }
    }
    /// The pages last kept in the window, to log each change.
    @ObservationIgnored var lastStaged: [String] = []

    /// When the app last went to the background, while it is there.
    @ObservationIgnored var backgroundAt: Date?

    /// Each tab's visit with media allowed, kept for its page's life and
    /// past it, so a page let go and made again keeps the visit.
    @ObservationIgnored var visits: [String: Page.Visit] = [:]

    /// The tabs whose page refused media, by the choice that refused it,
    /// until the tab's next load: Ask first's for the bar's ask, Always
    /// deny's for the shield's mark.
    var mediaRefused: [String: SiteRules.Media] = [:] {
        didSet { refreshBar() }
    }
    /// The tabs whose ask the user closed, until the tab's next load.
    var askClosed: Set<String> = [] {
        didSet { refreshBar() }
    }

    // MARK: Visits

    /// How the next page a tab loads was reached, when the user picked it
    /// in the Launcher or Favorites: Places' transition for its visit.
    @ObservationIgnored private var visitTransition: [String: UInt32] = [:]
    /// The tabs whose pages are being put back from their saved state,
    /// which is no visit.
    @ObservationIgnored var restoring: Set<String> = []
    /// The Back and Forward pages each tab's page borrowed from its node
    /// (`BorrowedTrail`).
    @ObservationIgnored var borrowed: [String: BorrowedTrail] = [:]
    /// The tabs whose pages are loading a borrowed page, a step through
    /// history and no visit.
    @ObservationIgnored var steppingBorrowed: Set<String> = []
    /// The visit each page last recorded, so its title can follow.
    @ObservationIgnored private var lastVisit: [String: (url: String, id: String, at: Date, title: String)] = [:]

    /// `isPrivate` is the page's own, fixed when it was made: a closing
    /// private tab leaves the session's ids while its page still reports,
    /// and asking the model then would call it the user's.
    func navigated(tabId: String, url: URL, title: String, isPrivate: Bool, fromHistory: Bool) {
        if let opening = windowsOpening[tabId] {
            guard !opening.adding, AppModel.opensHere(url.absoluteString) else { return }
            addWindowTab(tabId, url: url)
            return
        }
        // The page has held this address for `Page.settle`, as the tree
        // takes it, so the state written matches the tab's address at the
        // next launch. A force quit or a crash gives no later chance.
        if saveState(tabId) == .written {
            #if DEBUG
            Diagnostics.log("page states: a live tab's state written after it settled")
            #endif
        }
        let view = pages[tabId]?.view
        let stepped = view.map { notePageForTrail(tabId, $0, fromHistory: fromHistory) } ?? false
        // A new page drops the borrowed forward pages, which no change of
        // WebKit's own reports.
        if tabId == currentTabId { refreshState() }
        let trail = view.map { trail(of: tabId, $0) }
        Task { await model.followNavigation(tabId: tabId, url: url, title: title, trail: trail, isPrivate: isPrivate) }
        // A private tab's pages are never history.
        guard !isPrivate else { return }
        Task { await recordVisit(tabId: tabId, url: url, title: title, fromHistory: fromHistory || stepped) }
    }

    /// A page at a new address is a visit, as Places records one; the same
    /// address with a new title updates that visit's title. Back and Forward
    /// record none, as Gecko adds no visit for a history load
    /// (`nsDocShell::ShouldUpdateGlobalHistory`).
    private func recordVisit(tabId: String, url: URL, title: String, fromHistory: Bool) async {
        if restoring.remove(tabId) != nil || fromHistory {
            lastVisit[tabId] = (url.absoluteString, "", .now, title)
            return
        }
        if let last = lastVisit[tabId], last.url == url.absoluteString {
            guard !last.id.isEmpty, !title.isEmpty, title != last.title else { return }
            lastVisit[tabId]?.title = title
            await model.setVisitTitle(last.id, url: last.url, title: title, at: last.at)
            return
        }
        let transition = visitTransition.removeValue(forKey: tabId) ?? HistoryPage.link
        let workspace = model.workspace(of: tabId) ?? Self.pinParts(tabId)?.workspace
        let at = Date.now
        guard let id = await model.recordVisit(url: url, title: title, transition: transition, workspace: workspace) else { return }
        lastVisit[tabId] = (url.absoluteString, id, at, title)
    }

    func refreshState() {
        let view = pages[currentTabId ?? ""]?.view
        canGoBack = view.map { canStepBack(currentTabId ?? "", $0) } ?? false
            || pages[currentTabId ?? ""]?.failureCoversPage == true
        canGoForward = view.map { canStepForward(currentTabId ?? "", $0) } ?? false
        loading = view?.isLoading ?? false
        progress = view?.estimatedProgress ?? 0
        let failure = pages[currentTabId ?? ""]?.failure
        if failure != loadFailure { loadFailure = failure }
        currentTitle = view?.title
        pinOffSaved = currentTabId.flatMap { pin(for: $0) == nil ? nil : pages[$0] }?.offSaved ?? false
        currentURL = pages[currentTabId ?? ""]?.address
        refreshBar()
    }

    // MARK: Pins

    /// Whether the pin in front is off its saved page, which shows its
    /// Back button.
    private(set) var pinOffSaved = false
}

/// A background task begun as the app leaves the front, ended once, by
/// whichever comes first: its work done or its time out.
@MainActor
private final class BackgroundTask {
    var id = UIBackgroundTaskIdentifier.invalid

    func end() {
        guard id != .invalid else { return }
        UIApplication.shared.endBackgroundTask(id)
        id = .invalid
    }
}
