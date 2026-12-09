// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation

/// The `sval://` links Sval's extensions open the app with: the share
/// sheet's Open in Sval, and the New Tab and New Private Tab controls. An
/// extension can't open an `https` address itself, since iOS sends that to
/// the default browser, which may be another app. Only Sval claims `sval`.
enum SvalLink: Equatable {
    /// Open the web address in a new tab.
    case open(URL)
    case newTab
    case newPrivateTab

    static let scheme = "sval"

    var url: URL? {
        var parts = URLComponents()
        parts.scheme = Self.scheme
        switch self {
        case .open(let page):
            parts.host = "open"
            parts.queryItems = [URLQueryItem(name: "url", value: page.absoluteString)]
        case .newTab:
            parts.host = "new-tab"
        case .newPrivateTab:
            parts.host = "new-private-tab"
        }
        return parts.url
    }

    /// What a `sval://` link asks for, else nil.
    init?(_ link: URL) {
        guard link.scheme?.lowercased() == Self.scheme else { return nil }
        switch link.host?.lowercased() {
        case "open":
            guard let value = URLComponents(url: link, resolvingAgainstBaseURL: false)?
                .queryItems?.first(where: { $0.name == "url" })?.value,
                let page = URL(string: value)
            else { return nil }
            self = .open(page)
        case "new-tab":
            self = .newTab
        case "new-private-tab":
            self = .newPrivateTab
        default:
            return nil
        }
    }
}
