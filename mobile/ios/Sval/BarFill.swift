// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import UIKit
import WebKit

/// Fills the page's foot behind the bar with the colour of the page just
/// above the bar, wherever the page has nothing of its own to show there.
///
/// WebKit ends the layout viewport at the bar's top
/// (`obscuredContentInsets`), so a fixed element that fills the screen,
/// such as a video player, stops there, and so does an app's page that
/// scrolls a box of its own sized to the viewport. Behind the bar and
/// below it, the document's own background shows, often a colour the
/// page never shows elsewhere. WebKit carries a fixed element's own
/// background colour into that room, and a document longer than the
/// viewport draws its content there. `WKWebView.h` leaves the rest of
/// that room for the app to cover, and offers no colour for it, so the
/// fill reads one from a snapshot of the row just above the bar.
final class BarFill: UIView {
    static let message = "svalBarEdge"

    /// Says whether the bar's room needs the fill: when the whole document
    /// fits the layout viewport, or the element at the middle of the
    /// layout viewport's last row is, or sits in, a fixed or sticky
    /// element that WebKit leaves the room empty under. It says so at
    /// once, then at most every half second while the page changes,
    /// scrolls or resizes, and once more a second and a half after the
    /// last change. A room the page fills is said
    /// once until that changes, and every check that finds a room to fill
    /// says so, since its colour may have changed.
    static let script = """
        (() => {
          if (window.top !== window) return;
          let said = null, waiting = false, settled = 0;
          // WebKit paints a fixed element's own background colour into the
          // obscured room when it has one and no backdrop filter
          // (`LocalFrameView::fixedContainerEdges`). A player that shows
          // a video, with no colour of its own, gets nothing there.
          const paintsTheRoom = style => {
            const backdrop = style.backdropFilter || style.webkitBackdropFilter || "none";
            const channels = style.backgroundColor.match(/[\\d.]+/g) || [];
            const alpha = channels.length > 3 ? Number(channels[3]) : channels.length ? 1 : 0;
            return backdrop === "none" && alpha > 0;
          };
          const check = () => {
            waiting = false;
            const x = innerWidth / 2, y = innerHeight - 1;
            const root = document.scrollingElement || document.documentElement;
            // A long page keeps its own background under its end, where
            // the scroll view's room lets it rest clear of the bar.
            let edge = root.scrollHeight <= innerHeight + 1;
            for (let e = edge ? null : document.elementFromPoint(x, y); e; e = e.parentElement) {
              const style = getComputedStyle(e);
              if (style.position !== "fixed" && style.position !== "sticky") continue;
              edge = !paintsTheRoom(style);
              break;
            }
            if (!edge && said === false) return;
            said = edge;
            window.webkit.messageHandlers.\(message).postMessage(edge);
          };
          // A page's controls fade in and out over a moment, so a change
          // is checked again once it has had time to settle.
          const soon = () => {
            clearTimeout(settled);
            settled = setTimeout(check, 1500);
            if (waiting) return;
            waiting = true;
            setTimeout(check, 500);
          };
          const start = () => {
            check();
            // The page may not have drawn yet, so its colour is read again
            // once it settles.
            soon();
            addEventListener("load", soon);
            new MutationObserver(soon).observe(document.documentElement,
              { attributes: true, childList: true, subtree: true });
            // A box of the page's own scrolls without a scroll event on the
            // window, so the event is caught as it goes down.
            addEventListener("scroll", soon, { passive: true, capture: true });
            addEventListener("resize", soon);
            addEventListener("transitionend", soon);
            addEventListener("animationend", soon);
            // A page back from the back-forward cache commits afresh
            // without running this script again.
            addEventListener("pageshow", event => {
              if (event.persisted) { said = null; check(); }
            });
          };
          if (document.readyState === "loading") {
            addEventListener("DOMContentLoaded", start, { once: true });
          } else {
            start();
          }
        })();
        """

    /// What the page last said of its edge, nil before it has said.
    private(set) var edge: Bool?
    /// Each sample's number, so a slow snapshot never paints over a newer
    /// answer.
    private var sampling = 0

    /// A fill whose script reports the edge of each page that a web view
    /// made from `configuration` shows. A web view copies its
    /// configuration, so this comes before the view is made.
    static func make(for configuration: WKWebViewConfiguration) -> BarFill {
        let fill = BarFill()
        configuration.userContentController.addUserScript(WKUserScript(
            source: script, injectionTime: .atDocumentStart, forMainFrameOnly: true, in: .defaultClient))
        configuration.userContentController.add(EdgeReport(fill: fill), contentWorld: .defaultClient, name: message)
        return fill
    }

    /// Puts the fill over the foot of `view`, the web view it reports for.
    func attach(to view: WKWebView) {
        view.addSubview(self)
        refit()
    }

    /// The fill `view` holds, for the page stage, which changes the bar's
    /// room.
    static func of(_ view: WKWebView) -> BarFill? {
        view.subviews.lazy.compactMap { $0 as? BarFill }.first
    }

    private override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        accessibilityElementsHidden = true
        isHidden = true
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private var page: WKWebView? { superview as? WKWebView }

    /// Spans the bar's room, from the top of the bar's room to the page's
    /// foot, and samples again, since the row above it moved.
    func refit() {
        guard let page else { return }
        let cover = page.obscuredContentInsets.bottom
        frame = CGRect(x: 0, y: page.bounds.height - cover, width: page.bounds.width, height: cover)
        autoresizingMask = [.flexibleWidth, .flexibleTopMargin]
        if edge == true { sample() }
    }

    /// A new document says its edge afresh.
    func pageChanged() {
        edge = nil
        sampling += 1
        isHidden = true
    }

    fileprivate func edgeSaid(_ edge: Bool) {
        self.edge = edge
        if edge {
            sample()
        } else {
            sampling += 1
            isHidden = true
        }
    }

    private func sample() {
        guard let page, frame.height > 0, page.bounds.width > 0 else { return }
        sampling += 1
        let asked = sampling
        let configuration = WKSnapshotConfiguration()
        // At the page's own width: scaled down, the row shrinks below a
        // pixel, and near the layout viewport's foot WebKit returns it blank.
        configuration.rect = CGRect(x: 0, y: frame.minY - 1, width: page.bounds.width, height: 1)
        // A page reports its edge before WebKit has put its first frame on
        // screen, and a snapshot taken then comes back blank.
        configuration.afterScreenUpdates = true
        page.takeSnapshot(with: configuration) { [weak self] image, _ in
            MainActor.assumeIsolated {
                guard let self, asked == self.sampling, let image, let color = Self.average(image) else { return }
                self.backgroundColor = color
                self.isHidden = false
            }
        }
    }

    /// The mean colour of `image`'s pixels, nil when it has none to read.
    static func average(_ image: UIImage) -> UIColor? {
        guard let cgImage = image.cgImage, cgImage.width > 0, cgImage.height > 0 else { return nil }
        let width = cgImage.width, height = cgImage.height
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        let drawn = pixels.withUnsafeMutableBytes { bytes -> Bool in
            guard let context = CGContext(data: bytes.baseAddress, width: width, height: height, bitsPerComponent: 8,
                                          bytesPerRow: width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                          bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { return false }
            context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard drawn else { return nil }
        var sums = [0, 0, 0]
        for pixel in stride(from: 0, to: pixels.count, by: 4) {
            for channel in 0..<3 { sums[channel] += Int(pixels[pixel + channel]) }
        }
        let count = CGFloat(width * height * 255)
        return UIColor(red: CGFloat(sums[0]) / count, green: CGFloat(sums[1]) / count,
                       blue: CGFloat(sums[2]) / count, alpha: 1)
    }
}

/// Hands the page's edge report to its fill, without the content
/// controller, which holds its handlers strongly, keeping the fill alive.
private final class EdgeReport: NSObject, WKScriptMessageHandler {
    weak var fill: BarFill?

    init(fill: BarFill) {
        self.fill = fill
    }

    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        guard message.frameInfo.isMainFrame, let edge = message.body as? Bool else { return }
        MainActor.assumeIsolated { fill?.edgeSaid(edge) }
    }
}
