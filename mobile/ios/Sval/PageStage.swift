// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import SwiftUI
import WebKit

/// Shows a page that `Browser` owns. The page outlives this view, so it
/// keeps its place when the view is rebuilt.
struct WebContainer: UIViewRepresentable {
    /// Back to front; the last is the page in front. The others are tabs
    /// playing behind it (`Browser.stagedPages`): they stay in the window,
    /// hidden from VoiceOver and touch.
    let pages: [WKWebView]
    /// Whether the last page is the one in front. A split in front shows
    /// its panes itself, and every page here is behind it.
    var showsFront = true
    /// How much of the page's foot the bar covers.
    var bottomCover: CGFloat = Browser.barRoom + Browser.pageGap
    /// The least and the most of the page's foot the bar ever covers: the
    /// folded pill's room and the open bar's. WebKit sizes the page's
    /// `lv*` units to the first and its `sv*` units to the second
    /// (`WKWebView.setMinimumViewportInset(_:maximumViewportInset:)`).
    var smallestCover: CGFloat = Browser.foldedBarRoom + Browser.pageGap
    var largestCover: CGFloat = Browser.barRoom + Browser.pageGap
    /// The Workspace's colour, which pull to refresh's spinner takes
    /// where it reads on the page (`Page.spinnerColor`).
    let tint: WorkspaceTint?

    func makeUIView(context: Context) -> PageStage {
        let stage = PageStage()
        updateUIView(stage, context: context)
        return stage
    }

    func updateUIView(_ stage: PageStage, context: Context) {
        if showsFront, let front = pages.last { front.coverFoot(bottomCover) }
        let smallest = UIEdgeInsets(top: 0, left: 0, bottom: smallestCover, right: 0)
        let largest = UIEdgeInsets(top: 0, left: 0, bottom: largestCover, right: 0)
        for page in pages where page.minimumViewportInset != smallest || page.maximumViewportInset != largest {
            page.setMinimumViewportInset(smallest, maximumViewportInset: largest)
        }
        for page in pages { (page.scrollView.refreshControl as? PullRefresh)?.tint = tint }
        // The page's end is where the bar opens, so the room is the open
        // bar's (`BarFold`).
        stage.endRoom = largestCover
        stage.show(pages, showsFront: showsFront)
    }
}

extension WKWebView {
    /// Tells WebKit how much of the page's foot the bar covers, so fixed
    /// and sticky elements stay clear of it, and spans the page's fill
    /// across that room (`BarFill`).
    func coverFoot(_ cover: CGFloat) {
        guard obscuredContentInsets.bottom != cover else { return }
        obscuredContentInsets = UIEdgeInsets(top: 0, left: 0, bottom: cover, right: 0)
        BarFill.of(self)?.refit()
    }

    /// Lets the page scroll its end clear of the bar, `cover` points from
    /// the view's foot. `obscuredContentInsets` shrinks only the layout
    /// viewport: the scroll view still stops with the document's end at
    /// the view's foot, under the bar, where its links can't be reached.
    /// The scroll view already keeps the foot's safe area clear, `safeArea`
    /// points, so it adds only the rest.
    func keepEndClear(of cover: CGFloat, safeArea: CGFloat) {
        let room = max(0, cover - safeArea)
        if scrollView.contentInset.bottom != room { scrollView.contentInset.bottom = room }
    }
}

/// The view `WebContainer` puts its pages in. A split's pane can take a
/// page from it as the split closes, when the pane is updated after the
/// page has come here, and nothing would put it back until the next
/// update: the stage takes back a page it still shows once the update is
/// over.
final class PageStage: UIView {
    private var pages: [WKWebView] = []
    private var showsFront = true
    private var arranging = false
    /// The room each page keeps clear at its end.
    var endRoom: CGFloat = 0 {
        didSet { keepEndsClear() }
    }

    override func safeAreaInsetsDidChange() {
        super.safeAreaInsetsDidChange()
        keepEndsClear()
    }

    /// A page fills the stage, so it has the stage's safe area.
    private func keepEndsClear() {
        for page in pages { page.keepEndClear(of: endRoom, safeArea: safeAreaInsets.bottom) }
    }

    func show(_ pages: [WKWebView], showsFront: Bool) {
        self.pages = pages
        self.showsFront = showsFront
        arrange()
        keepEndsClear()
    }

    override func willRemoveSubview(_ subview: UIView) {
        super.willRemoveSubview(subview)
        // A stage being released lets its pages go here, and a weak
        // reference to it then stops the app. Such a stage has no
        // superview, which would hold it, and one out of the view tree
        // shows nothing until `show` arranges it.
        guard superview != nil, !arranging, pages.contains(where: { $0 === subview }) else { return }
        DispatchQueue.main.async { [weak self] in self?.arrange() }
    }

    private func arrange() {
        guard subviews.map(ObjectIdentifier.init) != pages.map(ObjectIdentifier.init)
                || subviews.last?.isUserInteractionEnabled != showsFront else { return }
        arranging = true
        defer { arranging = false }
        #if DEBUG
        if Page.pageDiagnostics {
            Diagnostics.log("tabs: the window shows \(pages.count) page(s), was \(subviews.count)")
        }
        #endif
        for view in subviews where !pages.contains(where: { $0 === view }) {
            view.removeFromSuperview()
        }
        for (index, page) in pages.enumerated() {
            if page.superview !== self {
                place(page)
            }
            insertSubview(page, at: index)
            let inFront = showsFront && index == pages.count - 1
            page.accessibilityElementsHidden = !inFront
            page.isUserInteractionEnabled = inFront
        }
    }

    private func place(_ page: WKWebView) {
        page.removeFromSuperview()
        page.translatesAutoresizingMaskIntoConstraints = false
        addSubview(page)
        NSLayoutConstraint.activate([
            page.leadingAnchor.constraint(equalTo: leadingAnchor),
            page.trailingAnchor.constraint(equalTo: trailingAnchor),
            page.topAnchor.constraint(equalTo: topAnchor),
            page.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
    }
}

/// Holds the page a Workspace swipe slides in beside the page in front.
/// The page stage takes the page from it once the swipe switches, in the
/// same update, so the page moves across without loading again.
struct IncomingPage: UIViewRepresentable {
    let page: WKWebView?

    func makeUIView(context: Context) -> IncomingHost {
        let host = IncomingHost()
        updateUIView(host, context: context)
        return host
    }

    func updateUIView(_ host: IncomingHost, context: Context) {
        for view in host.subviews where view !== page { view.removeFromSuperview() }
        guard let page, page.superview !== host else { return }
        page.translatesAutoresizingMaskIntoConstraints = false
        page.isUserInteractionEnabled = false
        page.accessibilityElementsHidden = true
        host.addSubview(page)
        NSLayoutConstraint.activate([
            page.leadingAnchor.constraint(equalTo: host.leadingAnchor),
            page.trailingAnchor.constraint(equalTo: host.trailingAnchor),
            page.topAnchor.constraint(equalTo: host.topAnchor),
            page.bottomAnchor.constraint(equalTo: host.bottomAnchor),
        ])
    }

    static func dismantleUIView(_ host: IncomingHost, coordinator: ()) {
        host.subviews.forEach { $0.removeFromSuperview() }
    }
}

/// The view `IncomingPage` puts its page in, which `Browser.swipePage`
/// tells apart from the stage and a split's panes.
final class IncomingHost: UIView {}
