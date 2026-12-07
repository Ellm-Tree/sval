// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import SwiftUI

/// Custom's lists, pushed from Settings: every list Sval knows and each one
/// the user added, by category, each with a switch, as the desktop's
/// Settings shows them (`settings-blocking.js`). Under a curated level the
/// switches show the level's lists, and the first change switches to
/// Custom with them. Each change is one synced write, the same the desktop
/// makes, so either device's edit shows on the other.
struct CustomListsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.appearance) private var scheme
    @Environment(\.sheetTint) private var sheetTint
    /// Closes the sheet the page was pushed onto, as Settings' Done does.
    let onDone: () -> Void
    /// The category an address is being added under.
    @State private var adding: String?

    var body: some View {
        let theme = Theme(scheme, tint: sheetTint)
        let settings = model.settings
        let on = BlockingLevel.shownOn(settings: settings)
        let added = BlockingLevel.added(settings: settings)
        let waiting = Set(BlockingLevel.waiting(settings: settings, allowedHere: model.browser.blocker.allowedHere)
            .map(\.id))
        Form {
            ForEach(BlockingCatalog.categories, id: \.id) { category in
                let known = BlockingCatalog.lists.filter { $0.category == category.id }
                let own = added.filter { $0.category == category.id }
                Section {
                    ForEach(known) { list in
                        Toggle(list.title, isOn: binding(list.id, on: on))
                    }
                    ForEach(own) { list in
                        VStack(alignment: .leading, spacing: 8) {
                            Toggle(isOn: binding(list.id, on: on)) {
                                Text(list.url)
                                    .lineLimit(2)
                                    .truncationMode(.middle)
                            }
                            if waiting.contains(list.id) {
                                // Borderless, so a tap on the row's switch
                                // doesn't reach the button too, as a Form
                                // row hands a tap to every button in it.
                                Button("Allow on This \(UIDevice.current.model)") { model.allowAddedList(list.url) }
                                    .buttonStyle(.borderless)
                            }
                        }
                        .swipeActions {
                            Button("Remove", role: .destructive) {
                                write(BlockingLevel.removeList(list.id, settings: model.settings))
                            }
                        }
                    }
                    Button("Add List by Address") { adding = category.id }
                } header: {
                    SectionCaption(category.label, color: theme.muted)
                }
                .listRowBackground(theme.cell)
            }
        }
        .foregroundStyle(theme.text)
        .sheetGround(glass: true)
        .sheetPage("Custom Lists", onDone: onDone)
        .textPrompt("Add a List to \(label(adding))", item: $adding, placeholder: "https://", confirm: "Add",
                    keyboard: .URL, submit: .done, initial: { _ in "" },
                    value: { BlockingLevel.normalizedAddress($0) }) { category, url in
            guard let add = BlockingLevel.addList(url, category: category, settings: model.settings) else { return }
            // Added here, so it downloads here, as the desktop's own
            // additions do.
            model.browser.blocker.allowHere(add.url)
            write(add.changes)
        }
    }

    private func label(_ category: String?) -> String {
        BlockingCatalog.categories.first { $0.id == category }?.label ?? "Other"
    }

    private func binding(_ id: String, on: Set<String>) -> Binding<Bool> {
        Binding(get: { on.contains(id) },
                set: { write(BlockingLevel.setList(id, on: $0, settings: model.settings)) })
    }

    private func write(_ changes: [(key: String, value: Any?)]) {
        guard !changes.isEmpty else { return }
        Task {
            model.browser.reloadWhenRulesChange = true
            await model.setSettings(changes)
        }
    }
}
