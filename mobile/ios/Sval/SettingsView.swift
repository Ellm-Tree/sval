// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import SwiftUI

/// Sync and blocking for this iPhone, pushed onto the Workspace sheet.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.theme) private var theme
    @Environment(\.sheetTint) private var sheetTint
    @Environment(\.openURL) private var openURL
    /// Closes the sheet Settings was pushed onto.
    var onDone: (() -> Void)?
    /// Whether it opens scrolled to Link Docking.
    var atLinkDocking = false
    @State private var leaving = false
    @State private var pairing = false
    @State private var clearing = false
    /// Whether the own copy keeps the sync data from before the update.
    @State private var beforeUpdate = false
    @State private var restoringBeforeUpdate = false
    @AppStorage(TabLayout.key) private var layout = TabLayout.list
    @AppStorage(AppModel.directKey) private var syncsDirectly = false
    @AppStorage(AppModel.placesKey) private var picksUp = true
    @AppStorage(AppModel.docksLinksKey) private var docksLinks = true


    var body: some View {
        ScrollViewReader { reader in
            Form {
                // A sync problem is what the Settings button's badge
                // pointed at, so it comes first.
                if syncProblem { syncSection }
                SheetSection("Show Tabs As", footnote: "Your choice applies only to this device.") {
                    Picker("Show Tabs As", selection: $layout) {
                        ForEach(TabLayout.allCases, id: \.self) { $0.label.tag($0) }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }
                SheetSection("Ad and Tracker Blocking", footnote: "The level applies to every site with Protections on. A new level takes a moment to start working.") {
                    BlockingLevelPicker()
                        .padding(.vertical, 4)
                    NavigationLink("Custom Lists") {
                        CustomListsView(onDone: done)
                    }
                }
                SheetSection("Video and Audio") {
                    // The choice for every site without one of its own, as
                    // the desktop's Settings › Sites sets it; it syncs.
                    Picker("All sites", selection: Binding(
                        get: { SiteRules(settings: model.settings).mediaDefault },
                        set: { choice in
                            let change = SiteRules.mediaDefaultChange(to: choice)
                            Task { await model.setSetting(change.key, to: change.value) }
                        })) {
                        ForEach(SiteRules.Media.allCases) { Text($0.words).tag($0) }
                    }
                    Toggle(isOn: Binding(get: { model.browser.keepPlaying }, set: { model.browser.keepPlaying = $0 })) {
                        Text("Keep playing after you leave a tab")
                            .font(.system(.body))
                    }
                    .tint(theme.action)
                    let sites = SiteRules(settings: model.settings).namesWithMediaChoice.count
                    if sites > 0 {
                        NavigationLink {
                            SitesView(onDone: done)
                        } label: {
                            LabeledContent("Sites", value: "\(sites)")
                        }
                        .font(.system(.body))
                    }
                }
                SheetSection {
                    Button("Clear Browsing Data…") { clearing = true }
                        .confirmationDialog("Clear Browsing Data?", isPresented: $clearing, titleVisibility: .visible) {
                            Button("Clear Browsing Data", role: .destructive) {
                                Task { await model.browser.clearBrowsingData() }
                            }
                        } message: {
                            Text("Sval deletes cookies, site data, cached files, site icons, and tab pictures from this device. Sval keeps your tabs, history, and settings.")
                        }
                }
                SheetSection("Default Browser", footnote: "In iOS Settings, tap Default Browser App, then Sval, so links you tap in other apps open in Sval.") {
                    // iOS lets only the user choose the default browser, on
                    // Sval's page in Settings.
                    Button("Open iOS Settings") {
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                    }
                }
                SheetSection(footnote: "Links from other apps open in the Workspaces your Link Docking rules choose. You can add and change rules in Sval on Mac, Windows, or Linux.") {
                    Toggle(isOn: $docksLinks) {
                        Label {
                            Text("Link Docking")
                                .font(.system(.body))
                        } icon: {
                            Image("link-docking").resizable().frame(width: Glyph.slot, height: Glyph.slot)
                        }
                    }
                    .tint(theme.action)
                    .id(Self.linkDocking)
                }
                if model.stage == .ready {
                    if !syncProblem { syncSection }
                    directSection
                } else {
                    SheetSection("Sync", footnote: "Your devices share your Workspaces through one folder in iCloud Drive, Dropbox, OneDrive, Google Drive, or Nextcloud, or on an SMB or WebDAV server.") {
                        Button("Set Up Sync…") {
                            model.setUpRequested = true
                            done()
                        }
                        .font(.system(.body))
                    }
                }
                if beforeUpdate {
                    SheetSection(footnote: "Sval 0.1.0-rc.15 syncs your Workspaces in a new way, and moved your sync data to the new system when you updated. If sync stopped working, you can restore the sync data this device had before you updated.") {
                        Button("Restore Data From Before the Upgrade…") { restoringBeforeUpdate = true }
                            .font(.system(.body))
                            .confirmationDialog("Restore Data From Before the Upgrade?", isPresented: $restoringBeforeUpdate,
                                                titleVisibility: .visible) {
                                Button("Restore", role: .destructive) {
                                    Task {
                                        await model.restoreFromBeforeUpdate()
                                        beforeUpdate = await model.hasDataFromBeforeUpdate()
                                    }
                                }
                            } message: {
                                Text("Sval goes back to the sync data this device had before the update. Changes you made on this device since the update, closed tabs included, are lost unless another device on this update has synced the changes.")
                            }
                    }
                }
                SheetSection {
                    NavigationLink("Licenses") {
                        LicensesView(onDone: done)
                    }
                    .font(.system(.body))
                    Button("Privacy Policy") { openPrivacyPolicy() }
                        .font(.system(.body))
                        .foregroundStyle(theme.text)
                }
            }
            .onAppear {
                if atLinkDocking { reader.scrollTo(Self.linkDocking, anchor: .center) }
            }
        }
        .foregroundStyle(theme.text)
        .sheetGround(glass: true)
        .sheetPage("Settings", onDone: done)
        .sheet(isPresented: $pairing) { PairingSheet().tintedSheet(sheetTint) }
        .task { beforeUpdate = await model.hasDataFromBeforeUpdate() }
    }

    private static let linkDocking = "link-docking"

    private var syncProblem: Bool { model.stage == .ready && SyncIndicator(model, now: .now).icon == .warning }

    private func openPrivacyPolicy() {
        guard let workspace = model.browser.workspaceId else { return }
        let side = model.browser.side
        Task { await model.browser.openNewTab(Self.privacyPolicy, in: workspace, side: side) }
        done()
    }

    private static let privacyPolicy = URL(string: "https://sval.app/privacy/")!

    private var syncSection: some View {
        SheetSection("Sync") {
            syncRow
            if let place = model.folderPlace {
                NavigationLink {
                    FolderDetail(place: place, onDone: done)
                } label: {
                    LabeledContent {
                        Text(place.short)
                            .lineLimit(1)
                            .truncationMode(.head)
                    } label: {
                        Text("Folder")
                    }
                    .font(.system(.body))
                }
            }
            Button("Sync with Another Device") { pairing = true }
                .font(.system(.body))
            Button("Leave This Folder", systemImage: "rectangle.portrait.and.arrow.right", role: .destructive) { leaving = true }
                .font(.system(.body))
                .foregroundStyle(theme.dangerText)
                .confirmationDialog("Leave This Folder?", isPresented: $leaving, titleVisibility: .visible) {
                    Button("Keep Workspaces on This Device") {
                        model.leaveFolder(startOver: false)
                        done()
                    }
                    Button("Start Over", role: .destructive) {
                        model.leaveFolder(startOver: true)
                        // First run opens as on a first launch, once the sheet
                        // Settings is in has gone.
                        model.setUpRequested = true
                        done()
                    }
                } message: {
                    Text("This device stops syncing with the folder, and your other devices keep syncing through the folder. Start Over also removes your Workspaces and Sval's copy of your sync key from this device. Any copy of the key in iCloud Keychain stays for your other devices.")
                }
        }
    }

    /// Direct sync (direct sync spec §9).
    @ViewBuilder private var directSection: some View {
        SheetSection(footnote: "While Sval is open, your Workspaces sync directly with Sval on Mac, Windows, and Linux wherever Crosslink Sync is turned on. Changes arrive within a few seconds on the same network or a private network like Tailscale, and Sval keeps syncing through the sync folder as well.") {
            Toggle(isOn: $syncsDirectly) {
                Label {
                    Text("Crosslink Sync")
                        .font(.system(.body))
                } icon: {
                    Image("crosslink").resizable().frame(width: Glyph.slot, height: Glyph.slot)
                }
            }
            .tint(theme.action)
            .onChange(of: syncsDirectly) { model.updateDirect() }
            ForEach(model.connectedNames, id: \.self) { name in
                LabeledContent(name, value: "Connected directly")
                    .font(.system(.body))
            }
        }
        SheetSection(footnote: "When you go to a tab you kept reading in Sval on Mac, Windows, or Linux, the page scrolls to where you left off.") {
            Toggle(isOn: $picksUp) {
                Text("Pick Up Where You Left Off")
                    .font(.system(.body))
            }
            .tint(theme.action)
            .disabled(!syncsDirectly)
            .onChange(of: picksUp) { model.placesSwitched() }
        }
    }

    private var syncRow: some View {
        TimelineView(.periodic(from: .now, by: 30)) { context in
            let sync = SyncIndicator(model, now: context.date)
            HStack(alignment: .top, spacing: Space.rowGap) {
                SyncMoon(icon: sync.icon, size: Tile.row, ring: theme.cell)
                VStack(alignment: .leading, spacing: Space.lines) {
                    Text(sync.title)
                        .font(.system(.body, weight: .semibold))
                    if !sync.detail.isEmpty {
                        Text(sync.detail)
                            .font(.system(.subheadline))
                            .foregroundStyle(theme.body)
                    }
                    // Updating Sval is what clears a newer version's warning, and the
                    // app has no updater to offer in its place.
                    if sync.icon == .offline || (sync.icon == .warning && model.newerVersion == nil) {
                        Button("Try Again") { model.passSoon() }
                            .foregroundStyle(theme.text)
                            .glassButtonStyle()
                            .padding(.top, 8)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 4)
        }
    }

    /// Closes the sheet Settings is in.
    private var done: () -> Void { onDone ?? { dismiss() } }
}

/// The sync folder's whole address, and who it signs in as.
private struct FolderDetail: View {
    @Environment(\.theme) private var theme
    let place: (short: String, full: String, user: String?)
    /// Closes the sheet the page was pushed onto, as Settings' Done does.
    let onDone: () -> Void

    var body: some View {
        Form {
            SheetSection("Address") {
                Text(place.full)
                    .font(SvalFont.code(.callout))
                    .textSelection(.enabled)
            }
            if let user = place.user {
                SheetSection("User name") {
                    Text(user).textSelection(.enabled)
                }
            }
        }
        .foregroundStyle(theme.text)
        .sheetGround(glass: true)
        .sheetPage("Folder", onDone: onDone)
    }
}

/// Every site's blocking level, Off, Balanced, Strict or Custom, which
/// syncs. Custom's lists are picked on the desktop. While a new level's
/// rules compile, the note says so; open pages reload once they're ready.
struct BlockingLevelPicker: View {
    @Environment(AppModel.self) private var model
    @Environment(\.theme) private var theme
    /// The curated level a confirmation asks to leave Custom for.
    @State private var leaving: String?

    private var level: String { BlockingLevel.level(settings: model.settings) }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Picker("Ad and Tracker Blocking", selection: Binding(
                get: { level },
                set: { picked in
                    if level == "custom", picked != "custom" {
                        leaving = picked
                    } else {
                        choose(picked)
                    }
                })) {
                Text("Off").tag("off")
                Text("Balanced").tag("balanced")
                Text("Strict").tag("strict")
                Text("Custom").tag("custom")
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .confirmationDialog(leaving.map { "Switch to \(Self.label($0))?" } ?? "",
                                isPresented: Binding(get: { leaving != nil }, set: { if !$0 { leaving = nil } }),
                                titleVisibility: .visible, presenting: leaving) { picked in
                Button("Choose \(Self.label(picked))") { choose(picked) }
            } message: { picked in
                Text("Choosing \(Self.label(picked)) clears Custom's lists on all your devices.")
            }
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                if model.browser.blocker.applying {
                    ProgressView().controlSize(.mini)
                }
                Text(note)
                    .font(.system(.footnote))
                    .foregroundStyle(theme.muted)
            }
        }
    }

    /// Writes `picked` and what it changes with it in one write: a curated
    /// level clears Custom's set, and Custom starts from the level's lists,
    /// as on the desktop.
    private func choose(_ picked: String) {
        let changes = picked == "custom"
            ? BlockingLevel.customize(settings: model.settings)
            : BlockingLevel.choose(picked, settings: model.settings)
        guard !changes.isEmpty else { return }
        Task {
            model.browser.reloadWhenRulesChange = true
            await model.setSettings(changes)
        }
    }

    /// A level's name, as its segment shows it.
    private static func label(_ level: String) -> String {
        ["off": "Off", "balanced": "Balanced", "strict": "Strict", "custom": "Custom"][level] ?? level
    }

    /// The desktop's description of each level (`settings-blocking.js`).
    private var note: String {
        let name = Self.label(BlockingLevel.curated.contains(level) || level == "custom" ? level : "balanced")
        if model.browser.blocker.applying {
            return "Applying \(name) takes a moment, and goes on if you close this. Open pages reload when \(name) is ready."
        }
        return switch level {
        case "off": "Nothing is blocked."
        case "strict": "Adds lists that block more, including trackers in links, social widgets, and scam sites. Some sites may break."
        case "custom": "Uses the lists you pick in Custom Lists."
        default: "Blocks ads and trackers with lists that rarely break sites."
        }
    }
}
