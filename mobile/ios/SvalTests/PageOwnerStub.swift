// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import ObjectiveC
import WebKit
@testable import Sval

/// The owner of a page a test makes for itself: it allows everything,
/// keeps the page as it was made, and passes on the two events tests wait
/// for.
@MainActor
final class PageOwnerStub: PageOwner {
    var onLoad: (() -> Void)?
    var onFailure: (() -> Void)?
    /// Whether the page is a split's pane, which shows no failure over it.
    var inSplit = false

    func scriptAllowed(for action: WKNavigationAction, in view: WKWebView, of page: Page) -> Bool { true }
    func navigated(_ page: Page, to url: URL, title: String, fromHistory: Bool) {}
    func stateChanged(_ page: Page) {}
    func pressed(_ page: Page) {}
    func scrolled(_ page: Page, _ report: ScrollReport) {}
    func mediaChoice(for host: String?, on page: Page) -> SiteRules.Media { page.media }
    func remake(_ page: Page, loading url: URL?, why: String) {}
    func mediaBlocked(_ page: Page) {}
    func mediaGranted(_ page: Page) {}
    func loadFailed(_ page: Page) { onFailure?() }
    func showsFailure(of page: Page) -> Bool { !inSplit }
    func loadFailed(_ page: Page, overPage reason: String) {}
    func loaded(_ page: Page) { onLoad?() }
    func log(_ event: String, of page: Page) {}
    func visitEnded(_ page: Page) {}
    func pictureInPictureChanged(_ page: Page) {}
    func download(_ download: WKDownload, asked: Bool, from page: Page) {}
    func mediaReported(_ page: Page, playing: Bool, muted: Bool, gesture: Bool) {}
    func protectionsOn(for host: String, on page: Page) -> Bool { page.protected }
    func newWindow(from page: Page, configuration: WKWebViewConfiguration, for action: WKNavigationAction) -> WKWebView? { nil }
    func windowClosed(_ page: Page) {}
}

extension Page {
    private static var stubKey = 0

    /// A page with a `PageOwnerStub` of its own, which lives as long as
    /// the page: a page holds its owner weakly.
    static func stubbed(tabId: String = "tab", media: SiteRules.Media = .allow, store: PageStore? = nil,
                        configuration: WKWebViewConfiguration? = nil) -> Page {
        let stub = PageOwnerStub()
        let page = Page(tabId: tabId, media: media, store: store, configuration: configuration, owner: stub)
        objc_setAssociatedObject(page, &stubKey, stub, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return page
    }

    /// Told when the page commits a new document.
    var onLoad: (() -> Void)? {
        get { (owner as? PageOwnerStub)?.onLoad }
        set { (owner as? PageOwnerStub)?.onLoad = newValue }
    }

    /// Told when a load fails and leaves this page empty.
    var onFailure: (() -> Void)? {
        get { (owner as? PageOwnerStub)?.onFailure }
        set { (owner as? PageOwnerStub)?.onFailure = newValue }
    }
}
