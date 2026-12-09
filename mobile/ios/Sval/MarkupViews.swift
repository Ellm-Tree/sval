// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import SwiftUI

/// The Markup tab on the iPhone (markup spec §8.1): a capsule above the
/// bar on a page with notes, as the desktop's tab shows on one, which opens
/// the page's notes.
struct MarkupCapsule: View {
    @Environment(AppModel.self) private var model
    @Environment(\.sheetTint) private var sheetTint
    let colors: BarColors
    @State private var listing = false

    var body: some View {
        if let markup = model.browser.currentMarkup, !markup.notes.isEmpty {
            let count = markup.notes.count
            let title = "\(count) \(count == 1 ? "Markup Note" : "Markup Notes")"
            Button {
                listing = true
            } label: {
                Label {
                    Text(title)
                } icon: {
                    Image(markup.shown ? "markup-comment" : "markup-hidden")
                        .resizable()
                        .frame(width: Glyph.slot, height: Glyph.slot)
                }
                .font(.system(.subheadline, weight: .semibold))
                .padding(.horizontal, Space.glassInset)
                .frame(minHeight: RowMetrics.target)
            }
            .buttonStyle(.plain)
            .foregroundStyle(colors.ink)
            .glassCapsule(colors)
            .sheet(isPresented: $listing) {
                // As the site menu is shown from the bar.
                MarkupSheet(markup: markup)
                    .tintedSheet(sheetTint)
                    .presentationDetents([.medium, .large])
            }
            // A card's Reply asks here: the card is drawn in the page,
            // which presents nothing.
            .textPrompt("Reply", item: Binding(get: { markup.replying }, set: { markup.replying = $0 }),
                        placeholder: "Reply", confirm: "Send", initial: { _ in "" },
                        value: { text in
                            let said = text.trimmingCharacters(in: .whitespacesAndNewlines)
                            return said.isEmpty ? nil : said
                        },
                        save: { id, text in Task { await markup.reply(id, text) } })
        }
    }
}

/// The page's notes, as the desktop's sidebar lists them, drawn as the
/// site menu is: Show Markup, the link's notes with Keep Shared Notes,
/// then to-dos, comments, highlights and completed to-dos.
struct MarkupSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appearance) private var scheme
    @Environment(\.sheetTint) private var sheetTint
    let markup: PageMarkup
    /// The page's notes as a link or a file, once made.
    @State private var shared: URL?

    private var theme: Theme { Theme(scheme, tint: sheetTint) }

    var body: some View {
        Form {
            Section {
                Toggle(isOn: Binding(get: { markup.shown }, set: { shown in
                    Task { await model.setSetting(Markup.shownSetting, to: shown) }
                })) {
                    Label {
                        Text("Show Markup").font(.system(.body))
                    } icon: {
                        Image("markup-comment").resizable().frame(width: Glyph.slot, height: Glyph.slot)
                            .foregroundStyle(theme.muted)
                    }
                }
                .tint(theme.action)
                if let shared {
                    ShareLink(item: shared) {
                        rowLabel(icon: "square.and.arrow.up", title: "Share Markup Notes")
                    }
                    .buttonStyle(.plain)
                }
            }
            .listRowBackground(theme.cell)
            if !markup.shared.isEmpty {
                Section {
                    ForEach(markup.shared) { row($0) }
                } header: {
                    SectionCaption("Shared notes", color: theme.muted)
                }
                .listRowBackground(theme.cell)
                if markup.writes {
                    Section {
                        Button { Task { await markup.keep() } } label: {
                            rowLabel(icon: "tray.and.arrow.down", title: "Keep Shared Notes")
                        }
                        .buttonStyle(.plain)
                    }
                    .listRowBackground(theme.cell)
                }
            }
            ForEach(Markup.Section.allCases, id: \.self) { section in
                let notes = markup.stored.filter { $0.section == section }
                if !notes.isEmpty {
                    Section {
                        ForEach(notes) { row($0) }
                    } header: {
                        SectionCaption(section.title, color: theme.muted)
                    }
                    .listRowBackground(theme.cell)
                }
            }
        }
        .listSectionSpacing(.compact)
        .task(id: markup.stored.map(\.id)) { shared = markup.shareItem() }
        // A bar keeps the rows' scroll edge effect under the header.
        .safeAreaBar(edge: .top) {
            HStack(spacing: Space.rowGap) {
                // The desktop sidebar's glyph, in the site menu's well.
                Image("markup")
                    .resizable()
                    .frame(width: 22, height: 22)
                    .foregroundStyle(theme.text)
                    .frame(width: 46, height: 46)
                    .well(theme.well, edge: theme.divider, radius: Radius.tile(46))
                Text("Markup Notes")
                    .font(SvalFont.title(.title3))
                    .titleLines()
                    .frame(maxWidth: .infinity, alignment: .leading)
                CloseCircle { dismiss() }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 12)
        }
        .foregroundStyle(theme.text)
        .sheetGround()
    }

    /// An action's row, as the site menu draws one (`pageLabel`).
    private func rowLabel(icon: String, title: String) -> some View {
        HStack(spacing: Space.rowGap) {
            Image(systemName: icon)
                .font(.system(size: Glyph.row))
                .foregroundStyle(theme.muted)
                .frame(width: Glyph.slot, height: Glyph.slot)
            Text(title).font(.system(.body))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundStyle(theme.text)
        .frame(minHeight: RowMetrics.target)
        .contentShape(.rect)
    }

    /// A note's row: its kind's glyph, or a to-do's box, then what it says,
    /// who wrote it and when. A press opens it on the page; a swipe
    /// deletes it.
    private func row(_ note: Markup.Note) -> some View {
        HStack(spacing: Space.rowGap) {
            if let todo = note.todo, !note.fromLink {
                MarkupDoneButton(done: todo == Markup.done, enabled: markup.writes) {
                    Task { await markup.setDone(note.id, todo != Markup.done) }
                }
                .foregroundStyle(theme.muted)
            } else {
                Image(MarkupLayer.Mark.Kind(note).icon).resizable()
                    .frame(width: Glyph.slot, height: Glyph.slot)
                    .foregroundStyle(theme.muted)
                    .accessibilityHidden(true)
            }
            Button {
                dismiss()
                markup.reveal(note.id)
            } label: {
                MarkupRow(note: note, away: markup.away[note.id], theme: theme)
            }
            .buttonStyle(.plain)
            .disabled(markup.away[note.id] != nil && !note.selectors.isEmpty)
        }
        .frame(minHeight: RowMetrics.target)
        .swipeActions {
            if note.fromLink || markup.writes {
                Button("Delete", role: .destructive) { Task { await markup.delete(note.id) } }
            }
        }
    }
}

/// A to-do's box, which checks it off or opens it again, with the
/// desktop's glyphs (`markup-open`, `markup-done`).
struct MarkupDoneButton: View {
    let done: Bool
    let enabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(done ? "markup-done" : "markup-open")
                .resizable()
                .frame(width: Glyph.slot, height: Glyph.slot)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .accessibilityLabel(done ? "Reopen" : "Mark done")
    }
}

/// One note in the list: what it says, who wrote it when it is someone
/// else, and when, with why the page doesn't show it (`row` in
/// `markup-sidebar.mjs`).
struct MarkupRow: View {
    let note: Markup.Note
    let away: String?
    let theme: Theme

    var body: some View {
        VStack(alignment: .leading, spacing: Space.lines) {
            Text(note.excerpt).font(.system(.body)).lineLimit(3)
            if !note.own {
                MarkupAuthor(name: note.fromLink || note.shared ? "Shared by \(note.author)" : note.author,
                             app: note.app, shared: note.fromLink || note.shared)
                    .font(.footnote)
                    .foregroundStyle(theme.muted)
            }
            HStack(spacing: 6) {
                if let created = note.created {
                    Text(created, format: .relative(presentation: .named))
                }
                if let away {
                    Image(away == "hidden" ? "markup-hidden" : "markup-lost")
                        .resizable().frame(width: 12, height: 12)
                    Text(Self.awayLabel(away))
                }
            }
            .font(.footnote)
            .foregroundStyle(theme.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(.rect)
    }

    /// What a row says of a note the page doesn't show (`AWAY_LABELS`).
    static func awayLabel(_ why: String) -> String {
        why == "hidden" ? "Hidden on the page now" : "Not found on this page"
    }
}

/// Who wrote a note: an agent's app mark before its name, a person icon
/// before the name a link claims, as the desktop's card shows them.
struct MarkupAuthor: View {
    let name: String
    let app: String?
    let shared: Bool

    var body: some View {
        HStack(spacing: 4) {
            if let app, UIImage(named: "agent-brand-\(app)") != nil {
                Image("agent-brand-\(app)").resizable().frame(width: 12, height: 12)
            } else if shared {
                Image("markup-person").resizable().frame(width: 12, height: 12)
            }
            Text(name)
        }
    }
}

/// A note's card on the page (the desktop's `.note-card`), in the
/// Workspace's colours: who wrote it and when, a to-do's box, what it says,
/// its replies, and Delete and Close.
struct MarkupCard: View {
    let markup: PageMarkup
    let id: String
    let theme: Theme
    let width: CGFloat

    var body: some View {
        if let note = markup.notes.first(where: { $0.id == id }) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 10) {
                    let kind = MarkupLayer.Mark.Kind(note)
                    Label {
                        Text(kind.label)
                    } icon: {
                        Image(kind.icon).resizable().frame(width: 16, height: 16)
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(theme.accent)
                    if !note.own {
                        MarkupAuthor(name: note.author, app: note.app, shared: note.fromLink || note.shared)
                            .font(.caption.weight(.semibold))
                    }
                    Spacer(minLength: 0)
                    if note.fromLink || markup.writes {
                        circle("delete", label: "Delete") { Task { await markup.delete(note.id) } }
                    }
                    circle("close", label: "Close") { markup.close() }
                }
                if let away = markup.away[note.id] {
                    Text(MarkupRow.awayLabel(away)).font(.caption).foregroundStyle(theme.muted)
                }
                HStack(alignment: .top, spacing: 6) {
                    if let todo = note.todo, !note.fromLink {
                        MarkupDoneButton(done: todo == Markup.done, enabled: markup.writes) {
                            Task { await markup.setDone(note.id, todo != Markup.done) }
                        }
                    }
                    Text(note.text.isEmpty ? note.excerpt : note.text)
                        .font(.subheadline)
                        .foregroundStyle(note.text.isEmpty ? theme.muted : theme.text)
                        .textSelection(.enabled)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let created = note.created {
                    Text(created, format: .relative(presentation: .named))
                        .font(.caption2).foregroundStyle(theme.muted)
                }
                if !note.replies.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(note.replies) { answer in reply(answer) }
                    }
                }
                // A link's note takes no reply until it is kept, as on the
                // desktop (markup spec §7.2).
                if !note.fromLink, markup.writes {
                    Button("Reply", systemImage: "arrowshape.turn.up.left") { markup.replying = note.id }
                        .buttonStyle(.glass)
                }
            }
            .padding(10)
            .frame(width: width, alignment: .leading)
            .foregroundStyle(theme.text)
            .background(theme.sheet, in: .rect(cornerRadius: 14))
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(note.fromLink || note.shared ? Color(MarkupLayer.markup) : theme.line,
                                  style: StrokeStyle(lineWidth: 1, dash: note.fromLink || note.shared ? [4, 3] : []))
            }
            .shadow(color: Color(red: 3 / 255, green: 5 / 255, blue: 26 / 255).opacity(0.45), radius: 18, y: 12)
            .environment(\.colorScheme, theme.colorScheme)
        }
    }

    private func reply(_ reply: Markup.Reply) -> some View {
        let said = !reply.text.isEmpty ? reply.text
            : [Markup.done: "Marked done", Markup.open: "Reopened"][reply.status ?? ""] ?? ""
        return VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 6) {
                // A reply a link brought shows the person icon before the
                // name it claims, so no name passes as the user's own.
                MarkupAuthor(name: reply.own ? "You" : reply.author, app: reply.app,
                             shared: reply.record["sval:shared"] as? Bool == true)
                    .font(.caption.weight(.semibold))
                Spacer(minLength: 0)
                if let created = reply.created {
                    Text(created, format: .relative(presentation: .named)).font(.caption2).foregroundStyle(theme.muted)
                }
            }
            Text(said).font(.subheadline).textSelection(.enabled).fixedSize(horizontal: false, vertical: true)
        }
        .padding(.leading, 8)
        .overlay(alignment: .leading) {
            Rectangle().fill(reply.status == Markup.done ? theme.accent : theme.line).frame(width: 2)
        }
    }

    /// A round button with one of the desktop's glyphs.
    private func circle(_ icon: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(icon)
                .resizable()
                .frame(width: 16, height: 16)
                .frame(width: 32, height: 32)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .foregroundStyle(theme.muted)
        .accessibilityLabel(label)
    }
}
