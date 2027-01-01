// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import UIKit
import WebKit

/// The sites the user asked for the desktop version of, on this device: set
/// from the site menu, kept here and never synced, as `PageZoom` keeps a
/// zoom. A private tab's choice is held in memory for the session, since a
/// stored site would say where it went.
@MainActor
enum DesktopSite {
    private static let key = "desktopSites"
    private static var session: Set<String> = []

    /// Whether the site menu offers the choice. WebKit already asks for
    /// desktop sites on an iPad (`WKWebpagePreferences.ContentMode`).
    static var offered: Bool { UIDevice.current.userInterfaceIdiom == .phone }

    /// Whether pages of `host` ask for the desktop version. The choice is
    /// the whole site's, so it holds from `m.` to `www.`.
    static func isOn(for host: String, isPrivate: Bool) -> Bool {
        sites(isPrivate).contains(name(host))
    }

    static func set(_ on: Bool, for host: String, isPrivate: Bool) {
        var sites = sites(isPrivate)
        if on { sites.insert(name(host)) } else { sites.remove(name(host)) }
        if isPrivate {
            session = sites
        } else {
            UserDefaults.standard.set(sites.sorted(), forKey: key)
        }
    }

    /// Forgets the private session's choices as it ends.
    static func endSession() {
        session = []
    }

    private static func sites(_ isPrivate: Bool) -> Set<String> {
        isPrivate ? session : Set(UserDefaults.standard.stringArray(forKey: key) ?? [])
    }

    private static func name(_ host: String) -> String {
        SiteRules.site(of: host) ?? host.lowercased()
    }

    /// Safari's user agent on a Mac. WebKit's own for a desktop page ends in
    /// `Page.safariApplicationName`, whose "Mobile" brings a site's mobile
    /// version. Safari freezes the macOS and WebKit versions at these.
    static let userAgent: String = {
        let version = UIDevice.current.systemVersion.split(separator: ".").prefix(2).joined(separator: ".")
        return "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) "
            + "Version/\(version) Safari/605.1.15"
    }()

    /// Lays a page out as wide as a desktop window. On an iPhone WebKit
    /// follows a page's viewport tag in its desktop mode too, and a page that
    /// asks for the device's width gets its narrow layout. A page with no
    /// tag is laid out wide already.
    static func viewportScript() -> WKUserScript {
        WKUserScript(source: """
            (() => {
              const WIDE = "width=1024";
              const widen = () => {
                for (const tag of document.querySelectorAll("meta[name=viewport i]")) {
                  if (tag.content !== WIDE) tag.content = WIDE;
                }
              };
              const watch = new MutationObserver(widen);
              const options = { childList: true, subtree: true, attributes: true, attributeFilter: ["content"] };
              watch.observe(document, options);
              // Once parsed, only the head is watched: a page's scripts set
              // the tag there, and the body changes far more often.
              document.addEventListener("DOMContentLoaded", () => {
                widen();
                watch.disconnect();
                if (document.head) watch.observe(document.head, options);
              }, { once: true });
            })();
            """, injectionTime: .atDocumentStart, forMainFrameOnly: true, in: .defaultClient)
    }
}
