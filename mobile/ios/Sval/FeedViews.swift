// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import SwiftUI

/// A Satellite Feed's line under its name: what is wrong with its one fix,
/// or that it holds nothing, in the desktop's words (feeds spec §4,
/// `sval-panel-rows.js`). A feed that fills shows no line.
struct FeedLine: View {
    let feed: String
    let feeds: SatelliteFeeds
    let ink: (text: Color, muted: Color, backing: Color?)
    let accent: Color

    var body: some View {
        let status = feeds.status(of: feed)
        if let problem = status.status.flatMap(Self.problem) {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(problem.label)
                        .font(.system(.footnote, weight: .semibold))
                        .foregroundStyle(ink.text)
                    if let updated = status.updatedAt {
                        Text(Self.updated(updated))
                            .font(.system(.footnote))
                            .foregroundStyle(ink.muted)
                    }
                }
                .lineLimit(1)
                .minimumScaleFactor(0.85)
                .backed(ink.backing)
                Button(problem.fix) {
                    if status.status == .signedOut {
                        feeds.signingIn = .init(id: feed)
                    } else {
                        feeds.refresh(feed, asked: true)
                    }
                }
                .buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
                .controlSize(.small)
            }
        } else if status.status == .ok, feeds.isEmpty(feed) {
            Text(feeds.service(of: feed) == "rss" ? "No posts" : "All clear")
                .font(.system(.footnote))
                .foregroundStyle(ink.muted)
                .backed(ink.backing)
        }
    }

    private static func problem(_ status: FeedRecord.Status) -> (label: String, fix: String)? {
        switch status {
        case .ok: return nil
        case .signedOut: return ("Signed out", "Sign In")
        case .offline: return ("Can't connect", "Try Again")
        case .serviceError: return ("Service error", "Try Again")
        }
    }

    /// When the feed last filled, as the desktop's status line says it:
    /// "Updated 40 minutes ago."
    static func updated(_ at: Date, now: Date = .now) -> String {
        let ago = max(0, now.timeIntervalSince(at))
        if ago < 60 { return "Updated less than a minute ago." }
        let formatter = RelativeDateTimeFormatter()
        formatter.dateTimeStyle = .named
        let parts: DateComponents
        if ago >= 24 * 60 * 60 {
            parts = DateComponents(day: -Int(ago / (24 * 60 * 60)))
        } else if ago >= 60 * 60 {
            parts = DateComponents(hour: -Int(ago / (60 * 60)))
        } else {
            parts = DateComponents(minute: -Int(ago / 60))
        }
        return "Updated \(formatter.localizedString(from: parts))."
    }
}

/// The one thing the iPhone changes on a Satellite Feed: the sign-in it
/// uses itself. A token for GitHub, Forgejo and GitLab, a user name and
/// password for an RSS feed; the feed's own definition is the desktop's to
/// make and edit (feeds spec §1.2).
struct FeedSignInSheet: View {
    let feed: String
    let title: String
    /// Opens the service's token page in a tab of the feed's Workspace,
    /// which leaves the sheets for the page.
    let onOpen: (URL) -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.theme) private var theme
    @State private var token = ""
    @State private var user = ""
    @State private var password = ""
    /// The server the sheet opened for, which the sign-in is kept for.
    @State private var openedFor: String?
    @FocusState private var focused: Bool

    /// The permissions each service's token needs, as the desktop's
    /// `TOKEN_NOTES` names them.
    private static let tokenNotes = [
        "github": "Use a fine-grained token with read access to issues and pull requests.",
        "forgejo": "The token needs read:issue and read:repository.",
        "gitlab": "The token needs the read_api scope.",
    ]

    var body: some View {
        let feeds: SatelliteFeeds = model.feeds
        let service = feeds.service(of: feed)
        NavigationStack {
            Form {
                if service == "rss" {
                    SheetSection {
                        TextField("User name", text: $user)
                            .textContentType(.username)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .focused($focused)
                        SecureField("Password", text: $password)
                            .textContentType(.password)
                    }
                } else {
                    SheetSection(footnote: service.flatMap { Self.tokenNotes[$0] } ?? "") {
                        SecureField("Access token", text: $token)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .focused($focused)
                    }
                    if let page = feeds.tokenPage(of: feed) {
                        SheetSection {
                            Button("Open the token page") { onOpen(page) }
                        }
                    }
                }
            }
            .foregroundStyle(theme.text)
            .sheetGround()
            .navigationTitle(title)
            .sheetTitleMode(title)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    ConfirmButton("Save") {
                        let secret = service == "rss"
                            ? FeedServices.basicCredential(user: user, password: password)
                            : token.trimmingCharacters(in: .whitespacesAndNewlines)
                        feeds.signIn(feed, secret: secret, openedFor: openedFor)
                        dismiss()
                    }
                    .disabled(service == "rss" ? user.isEmpty : token.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear {
                openedFor = feeds.origin(of: feed)
                focused = true
            }
        }
    }
}
