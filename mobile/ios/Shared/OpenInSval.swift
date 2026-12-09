// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation

/// The link the share sheet's Open in Sval hands the app. The extension
/// can't open an `https` address itself: iOS sends that to the default
/// browser, which may be another app. So it wraps the address in Sval's own
/// scheme, which only Sval claims.
enum OpenInSval {
    static let scheme = "sval"
    static let host = "open"

    /// The `sval://open?url=` link that opens `page` in Sval.
    static func link(to page: URL) -> URL? {
        var parts = URLComponents()
        parts.scheme = scheme
        parts.host = host
        parts.queryItems = [URLQueryItem(name: "url", value: page.absoluteString)]
        return parts.url
    }

    /// The address a `sval://open?url=` link carries, else nil.
    static func page(in link: URL) -> URL? {
        guard link.scheme?.lowercased() == scheme, link.host?.lowercased() == host,
              let value = URLComponents(url: link, resolvingAgainstBaseURL: false)?
                  .queryItems?.first(where: { $0.name == "url" })?.value
        else { return nil }
        return URL(string: value)
    }
}
