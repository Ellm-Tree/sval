// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import AuthenticationServices
import CoreText
import SwiftUI
import UniformTypeIdentifiers

/// First run on the night sky, as the desktop's first run and home page
/// draw it: the folder, then the code, then the Workspaces arriving. The
/// main button stays at the bottom, in reach of the thumb.
struct FirstRunView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.horizontalSizeClass) private var horizontalSize
    @Environment(\.verticalSizeClass) private var verticalSize

    /// On an iPad the steps keep to the width iPadOS gives a sheet,
    /// centred under the sky. UIKit's readable content guide spans the
    /// whole width of an upright 11-inch iPad.
    static let sheetWidth: CGFloat = 580

    var body: some View {
        ZStack {
            NightSky()
            // A step fills the screen, its button at the foot, and scrolls
            // once large text or the keyboard leaves it too little room.
            GeometryReader { geometry in
                ScrollView {
                    Group {
                        if model.offeringDefaultBrowser, !model.welcoming {
                            DefaultBrowserStep()
                        } else {
                            switch model.stage {
                            case .chooseFolder: FolderSteps()
                            case .start: StartStep()
                            case .join: CodeStep()
                            case .ready: ArrivalStep()
                            }
                        }
                    }
                    .frame(minHeight: geometry.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            .frame(maxWidth: horizontalSize == .regular && verticalSize == .regular ? Self.sheetWidth : nil)
        }
        .foregroundStyle(.white)
        .preferredColorScheme(.dark)
    }
}

/// The night sky first run is drawn on: Sval's navy, lighter toward the
/// top, under the home page's stars.
struct NightSky: View {
    var body: some View {
        RadialGradient(
            colors: [Color(hex: Palette.navy), Color(hex: Palette.ink950)],
            center: UnitPoint(x: 0.5, y: 0.22), startRadius: 0, endRadius: 520)
            .overlay {
                Image("starfield").resizable().scaledToFill().opacity(Dim.starfield)
            }
            .ignoresSafeArea()
            .accessibilityHidden(true)
    }
}

/// First run's parts, in its type and colours. First run is always dark,
/// so it takes the dark theme's tokens, and its own field and well, which
/// sit deeper than the sheet's.
enum FirstRunStyle {
    private static let theme = Theme(.dark)
    static var lead: Color { theme.body }
    static var muted: Color { theme.muted }
    /// A field's prompt.
    static var prompt: Color { muted.opacity(0.7) }
    static var cyan: Color { theme.accent }
    static let field = Color(hex: 0x0C1446)
    static let well = Color(hex: Palette.night)
    static var warning: Color { theme.warning }
    static var danger: Color { theme.dangerText }
    /// The tick on a step that is done.
    static let done = Color(hex: 0x5EE08A)
    /// A tick, warning or error mark beside a step's text.
    static let statusGlyph = Font.system(size: 15)

    /// A step's content from the screen's sides, and its foot above the
    /// screen's edge.
    static let side: CGFloat = 20
    /// A step's headline below the step bar.
    static let top: CGFloat = 24
    /// A step's text inset from the edge of its lists and wells.
    static let textInset: CGFloat = 4
    /// A step's parts from each other.
    static let stack: CGFloat = 12

    static func headline(_ text: String, size: CGFloat = 30) -> some View {
        Text(text)
            .font(SvalFont.outfit(size, .heavy, relativeTo: .largeTitle))
            .tracking(-0.035 * size)
            .lineSpacing(-4)
    }

    /// The primary button at the foot of each step.
    static func primary(_ title: String, busy: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if busy { ProgressView().tint(.white) }
                Text(title)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.glassProminent)
        .controlSize(.extraLarge)
    }
}

/// Back, and dots for where the user is in the three steps.
private struct StepBar: View {
    let step: Int
    let onBack: (() -> Void)?
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // At the accessibility sizes Back reaches the dots at the centre,
        // so they go to the trailing edge.
        ZStack(alignment: typeSize.isAccessibilitySize && onBack != nil ? .trailing : .center) {
            PageDots(count: 3, current: step, on: FirstRunStyle.cyan, off: Color(hex: Palette.ice, opacity: 0.3),
                     height: 6, wide: 20, through: true)
            .accessibilityElement()
            .accessibilityLabel("Step \(step + 1) of 3")
            if let onBack {
                HStack {
                    Button(action: onBack) {
                        HStack(spacing: 2) {
                            Image(systemName: "chevron.left").font(.system(.title3, weight: .semibold))
                            Text("Back").font(.system(.body))
                        }
                        .foregroundStyle(FirstRunStyle.cyan)
                        .frame(minHeight: RowMetrics.target)
                    }
                    Spacer()
                }
            }
        }
        .padding(.horizontal, 8)
        .frame(minHeight: RowMetrics.target)
        // Back as a navigation bar's is: VoiceOver's escape gesture takes it.
        .accessibilityAction(.escape) { onBack?() }
    }
}

// MARK: The folder

private struct FolderSteps: View {
    @Environment(AppModel.self) private var model
    enum Step { case welcome, choose, dropbox, server }
    @State private var step: Step = .welcome
    @State private var picking = false

    var body: some View {
        Group {
            switch step {
            case .welcome: welcome
            case .choose: choose
            case .dropbox: DropboxStep { step = .choose }
            case .server: ServerStep { step = .choose }
            }
        }
        .animation(Motion.overlay, value: step)
        .fileImporter(isPresented: $picking, allowedContentTypes: [.folder]) { result in
            switch result {
            case .success(let url): Task { await model.chooseFolder(url) }
            case .failure(let error): model.message = error.localizedDescription
            }
        }
    }

    private var welcome: some View {
        VStack(spacing: 0) {
            VStack(spacing: 28) {
                Image("app-icon")
                    .resizable()
                    .frame(width: 112, height: 112)
                    .clipShape(.rect(cornerRadius: 26))
                    .shadow(color: Color(hex: Palette.neon, opacity: 0.35), radius: 30)
                    .accessibilityHidden(true)
                VStack(spacing: 0) {
                    FirstRunStyle.headline("Your Workspaces.", size: 40)
                    FirstRunStyle.headline("Now in your pocket.", size: 40)
                        .foregroundStyle(LinearGradient(
                            colors: [.white, Color(hex: Palette.neon), Color(hex: 0x0AA0FF)],
                            startPoint: .top, endPoint: .bottom))
                }
                .multilineTextAlignment(.center)
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isHeader)
                Text("Sval syncs through a folder you already have, with no account and no Sval cloud.")
                    .font(.system(.body))
                    .foregroundStyle(FirstRunStyle.lead)
                    .multilineTextAlignment(.center)
            }
            .frame(maxHeight: .infinity)
            VStack(spacing: 14) {
                FirstRunStyle.primary("Choose Your Folder") { step = .choose }
                Text("Choose the folder your other devices sync to, or an empty folder to start syncing from this \(UIDevice.current.model).")
                    .font(.system(.footnote))
                    .foregroundStyle(FirstRunStyle.muted)
                    .multilineTextAlignment(.center)
                // Sval browses without a folder, so setup can wait.
                Button("Not Now") {
                    model.message = nil
                    model.settingUp = false
                }
                .foregroundStyle(FirstRunStyle.cyan)
                .frame(minHeight: RowMetrics.target)
            }
        }
        .padding(.horizontal, 28)
        .padding(.bottom, FirstRunStyle.side)
    }

    private var choose: some View {
        VStack(alignment: .leading, spacing: FirstRunStyle.stack) {
            StepBar(step: 0) { step = .welcome }
            FirstRunStyle.headline("Where's your Sval folder?")
                .padding(.horizontal, FirstRunStyle.textInset)
                .padding(.top, FirstRunStyle.top)
                .accessibilityAddTraits(.isHeader)
            Text("Pick the folder your other devices sync to, or an empty one.")
                .font(.system(.body))
                .foregroundStyle(FirstRunStyle.lead)
                .padding(.horizontal, FirstRunStyle.textInset)
                .padding(.bottom, 14)
            List {
                Section {
                    option(icon: "icloud", title: "iCloud Drive", detail: "A folder in your iCloud Drive") { picking = true }
                    option(icon: "shippingbox", title: "Dropbox", detail: "A folder in your Dropbox") {
                        step = .dropbox
                    }
                    option(icon: "server.rack", title: "A server on your network", detail: "A shared folder on a Mac, PC, or NAS") {
                        step = .server
                    }
                }
                .listRowBackground(FirstRunStyle.field)
            }
            .scrollContentBackground(.hidden)
            .scrollBounceBehavior(.basedOnSize)
            if let message = model.message {
                WarningBox(title: message, detail: "")
            }
        }
        .padding(.horizontal, FirstRunStyle.side)
        .padding(.bottom, FirstRunStyle.side)
    }

    private func option(icon: String, title: String, detail: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: Space.rowGap) {
                Image(systemName: icon)
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(width: 48, height: 48)
                    .background(LinearGradient(colors: [Color(hex: 0x2FD0FF), Color(hex: 0x1557E0)],
                                               startPoint: .top, endPoint: .bottom),
                                in: .rect(cornerRadius: Radius.tile(48)))
                VStack(alignment: .leading, spacing: Space.lines) {
                    Text(title).font(.system(.body, weight: .semibold))
                    Text(detail)
                        .font(.system(.subheadline))
                        .foregroundStyle(FirstRunStyle.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Chevron(color: FirstRunStyle.muted)
            }
            .padding(.vertical, 6)
            .contentShape(.rect)
        }
        .foregroundStyle(.white)
    }
}

/// The server's address and sign-in. A field that likely needs fixing gets
/// the warning ring, and nothing typed is cleared.
private struct ServerStep: View {
    @Environment(AppModel.self) private var model
    let onBack: () -> Void

    @State private var host = ""
    @State private var share = ""
    @State private var path = ""
    @State private var username = ""
    @State private var password = ""
    @State private var working = false
    @State private var failure: Error?
    @State private var triedHost = ""
    /// The Server field, which takes the keyboard as the step opens.
    @FocusState private var serverFocused: Bool

    private enum Ring { case none, host, signIn, folder }

    private var ring: Ring {
        switch failure {
        case is ConnectorError:
            switch failure as! ConnectorError {
            case .Unreachable: .host
            case .SignIn: .signIn
            case .NotFound, .AccessDenied: .folder
            case .Other, .DropboxSignIn, .DropboxUnreachable: .none
            }
        case let error as SyncError where error == .notASvalFolder: .folder
        default: .none
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: FirstRunStyle.stack) {
            StepBar(step: 1, onBack: onBack)
            Form {
                Section {
                    FirstRunStyle.headline("Connect to your server")
                        .padding(.top, FirstRunStyle.top)
                        .accessibilityAddTraits(.isHeader)
                    if let failure { problem(failure) }
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 0, trailing: 4))
                Section {
                    field("Server", "192.168.1.20", text: $host, mono: true, ringed: ring == .host)
                        .keyboardType(.URL)
                        .focused($serverFocused)
                    field("Share", "Home", text: $share, ringed: ring == .folder)
                    field("Folder", "Optional", text: $path, ringed: ring == .folder)
                } header: {
                    caption("Server")
                }
                .listRowBackground(FirstRunStyle.field)
                Section {
                    field("User name", "", text: $username, ringed: ring == .signIn)
                        .textContentType(.username)
                    SecureField("", text: $password)
                        .textContentType(.password)
                        .modifier(FieldRow(label: "Password", ringed: ring == .signIn))
                } header: {
                    caption("Sign in")
                } footer: {
                    Text("Sval connects over SMB. The password stays in this \(UIDevice.current.model)'s Keychain.")
                        .font(.system(.footnote))
                        .foregroundStyle(FirstRunStyle.muted)
                }
                .listRowBackground(FirstRunStyle.field)
            }
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .scrollEdgeFade()
            .hidesKeyboard()
            FirstRunStyle.primary(failure == nil ? "Connect" : "Try Again", busy: working, action: connect)
                .disabled(working || host.trimmingCharacters(in: .whitespaces).isEmpty || share.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .textInputAutocapitalization(.never)
        .autocorrectionDisabled()
        .padding(.horizontal, FirstRunStyle.side)
        .padding(.bottom, FirstRunStyle.side)
        .onAppear { if host.isEmpty { serverFocused = true } }
    }

    private func caption(_ title: String) -> some View {
        SectionCaption(title, color: FirstRunStyle.muted)
    }

    private func field(_ label: String, _ prompt: String, text: Binding<String>, mono: Bool = false, ringed: Bool) -> some View {
        TextField("", text: text, prompt: Text(prompt).foregroundStyle(FirstRunStyle.prompt))
            .font(mono ? SvalFont.code(.body) : .system(.body))
            .modifier(FieldRow(label: label, ringed: ringed))
    }

    private func problem(_ error: Error) -> some View {
        let (title, detail): (String, String) = switch ring {
        case .host: ("Can't reach \(triedHost)", "Check that the server is on, and that this \(UIDevice.current.model) is on the same network.")
        case .signIn: ("\(triedHost) didn't accept that user name and password.", "")
        default: (error.localizedDescription, "")
        }
        return WarningBox(title: title, detail: detail)
    }

    private func connect() {
        working = true
        triedHost = host.trimmingCharacters(in: .whitespaces)
        Task {
            failure = await model.connectSmb(SmbLocation(
                host: triedHost,
                share: share.trimmingCharacters(in: .whitespaces),
                path: path.trimmingCharacters(in: .whitespaces),
                username: username, password: password))
            model.message = nil
            working = false
        }
    }
}

/// Signs in to Dropbox, then lists the user's Dropbox folders to choose the
/// one their computers sync through. Sval reaches Dropbox through Dropbox's
/// API, so any folder the desktop picked can be chosen.
private struct DropboxStep: View {
    @Environment(AppModel.self) private var model
    @Environment(\.webAuthenticationSession) private var webAuthenticationSession
    let onBack: () -> Void

    @State private var token: String?
    @State private var browser: DropboxFolder?
    /// The folder shown, by Dropbox path. Empty is the root.
    @State private var path = ""
    @State private var folders: [String] = []
    @State private var working = false
    @State private var failure: Error?

    var body: some View {
        VStack(alignment: .leading, spacing: FirstRunStyle.stack) {
            StepBar(step: 1, onBack: back)
            if browser == nil { signIn } else { chooser }
        }
        .padding(.horizontal, FirstRunStyle.side)
        .padding(.bottom, FirstRunStyle.side)
    }

    private var signIn: some View {
        VStack(alignment: .leading, spacing: FirstRunStyle.stack) {
            FirstRunStyle.headline("Sign in to Dropbox")
                .padding(.horizontal, FirstRunStyle.textInset)
                .padding(.top, FirstRunStyle.top)
                .accessibilityAddTraits(.isHeader)
            Text("Dropbox asks you to let Sval read and change your files. Sval reads and writes only the folder you choose next.")
                .font(.system(.body))
                .foregroundStyle(FirstRunStyle.lead)
                .padding(.horizontal, FirstRunStyle.textInset)
            if let failure { problem(failure) }
            Spacer()
            FirstRunStyle.primary("Sign In to Dropbox", busy: working, action: startSignIn)
                .disabled(working)
        }
    }

    private var chooser: some View {
        VStack(alignment: .leading, spacing: FirstRunStyle.stack) {
            FirstRunStyle.headline("Choose your Sval folder")
                .padding(.horizontal, FirstRunStyle.textInset)
                .padding(.top, FirstRunStyle.top)
                .accessibilityAddTraits(.isHeader)
            Text((["Dropbox"] + path.split(separator: "/").map(String.init)).joined(separator: " › "))
                .font(.system(.subheadline, weight: .medium))
                .foregroundStyle(FirstRunStyle.lead)
                .padding(.horizontal, FirstRunStyle.textInset)
            if let failure { problem(failure) }
            List {
                Section {
                    if folders.isEmpty && !working {
                        Text("No folders here")
                            .font(.system(.subheadline))
                            .foregroundStyle(FirstRunStyle.muted)
                            .frame(maxWidth: .infinity, minHeight: RowMetrics.chooser)
                    }
                    ForEach(folders, id: \.self) { folder in
                        Button { open(folder) } label: {
                            HStack(spacing: Space.rowGap) {
                                Image(systemName: "folder")
                                    .font(.system(size: Glyph.row))
                                    .foregroundStyle(FirstRunStyle.cyan)
                                Text(folder.split(separator: "/").last.map(String.init) ?? folder)
                                    .font(.system(.body))
                                    .lineLimit(1)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                Chevron(color: FirstRunStyle.muted)
                            }
                            .frame(minHeight: RowMetrics.target)
                            .contentShape(.rect)
                        }
                    }
                }
                .listRowBackground(FirstRunStyle.field)
            }
            .scrollContentBackground(.hidden)
            .scrollEdgeFade()
            FirstRunStyle.primary("Use This Folder", busy: working, action: choose)
                .disabled(working)
        }
    }

    private func problem(_ error: Error) -> some View {
        WarningBox(title: error.localizedDescription, detail: "")
    }

    /// Back goes up a folder while there is one to go up to.
    private func back() {
        if browser != nil, !path.isEmpty {
            load(String(path[..<(path.lastIndex(of: "/") ?? path.startIndex)]))
        } else {
            onBack()
        }
    }

    private func startSignIn() {
        working = true
        failure = nil
        Task {
            defer { working = false }
            let begun = dropboxSignIn(appKey: DropboxApp.key, redirect: DropboxApp.redirect)
            do {
                guard let url = URL(string: begun.url) else { return }
                let back = try await webAuthenticationSession.authenticate(
                    using: url, callbackURLScheme: DropboxApp.scheme)
                let items = URLComponents(url: back, resolvingAgainstBaseURL: false)?.queryItems ?? []
                guard let code = items.first(where: { $0.name == "code" })?.value else {
                    Diagnostics.log("dropbox: sign-in returned no code")
                    return
                }
                let token = try await Task.detached {
                    try dropboxFinishSignIn(appKey: DropboxApp.key, verifier: begun.verifier, code: code, redirect: DropboxApp.redirect)
                }.value
                let folder = try await Task.detached {
                    try DropboxFolder.connect(appKey: DropboxApp.key, refreshToken: token, root: "")
                }.value
                self.token = token
                browser = folder
                Diagnostics.log("dropbox: signed in")
                load("")
            } catch ASWebAuthenticationSessionError.canceledLogin {
                Diagnostics.log("dropbox: sign-in cancelled")
            } catch {
                Diagnostics.log("dropbox: sign-in failed \(Diagnostics.name(error))")
                failure = error
            }
        }
    }

    private func open(_ folder: String) {
        load(folder)
    }

    private func load(_ directory: String) {
        guard let browser else { return }
        working = true
        failure = nil
        Task {
            defer { working = false }
            do {
                folders = try await Task.detached { try browser.folders(directory: directory) }.value
                path = directory
            } catch {
                Diagnostics.log("dropbox: listing failed \(Diagnostics.name(error))")
                failure = error
            }
        }
    }

    private func choose() {
        guard let token else { return }
        working = true
        Task {
            failure = await model.connectDropbox(root: path, token: token)
            working = false
        }
    }
}

/// A labelled row of the server form, ringed in the warning colour when the
/// last try points at it.
private struct FieldRow: ViewModifier {
    let label: String
    let ringed: Bool

    func body(content: Content) -> some View {
        HStack(spacing: 12) {
            Text(label)
                .font(.system(.body))
                .foregroundStyle(FirstRunStyle.lead)
                .frame(width: 92, alignment: .leading)
            content
                .foregroundStyle(.white)
                .tint(FirstRunStyle.cyan)
        }
        .frame(minHeight: RowMetrics.target)
        .listRowBackground(ringed ? FirstRunStyle.warning.opacity(0.18) : FirstRunStyle.field)
        .accessibilityElement(children: .combine)
    }
}

// MARK: Starting a sync

/// The chosen folder holds no Sval data: this iPhone can be the first
/// device in it. Once started, the sync key's backup shows, to keep.
private struct StartStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        if let key = model.startedKey {
            BackupStep(backup: Codes.backup(of: key))
        } else {
            start
        }
    }

    private var start: some View {
        VStack(alignment: .leading, spacing: FirstRunStyle.stack) {
            StepBar(step: 2) { model.leaveFolder(startOver: false) }
            FirstRunStyle.headline("Start syncing here")
                .padding(.horizontal, FirstRunStyle.textInset)
                .padding(.top, FirstRunStyle.top)
                .accessibilityAddTraits(.isHeader)
            Text("This folder doesn't hold any Sval Workspaces yet. Sval on this \(UIDevice.current.model) can start syncing to this folder. Your other devices can then join this folder.")
                .font(.system(.subheadline))
                .foregroundStyle(FirstRunStyle.lead)
                .padding(.horizontal, FirstRunStyle.textInset)
            if let message = model.message {
                WarningBox(title: message, detail: "")
            }
            Spacer()
            FirstRunStyle.primary("Start Syncing") { model.startSync() }
        }
        .padding(.horizontal, FirstRunStyle.side)
        .padding(.bottom, FirstRunStyle.side)
    }
}

/// The new sync key's backup (key-storage spec, "Backup and recovery"),
/// as the desktop shows it when it starts a sync.
private struct BackupStep: View {
    @Environment(AppModel.self) private var model
    let backup: String

    var body: some View {
        VStack(alignment: .leading, spacing: FirstRunStyle.stack) {
            StepBar(step: 2, onBack: nil)
            FirstRunStyle.headline("Back up your sync key")
                .padding(.horizontal, FirstRunStyle.textInset)
                .padding(.top, FirstRunStyle.top)
                .accessibilityAddTraits(.isHeader)
            Text("Keep it in your password manager. With this key, a new device can open your Workspaces in this folder, even if you lose this \(UIDevice.current.model).")
                .font(.system(.subheadline))
                .foregroundStyle(FirstRunStyle.lead)
                .padding(.horizontal, FirstRunStyle.textInset)
            Text(backup)
                .font(SvalFont.code(.body, .medium))
                .textSelection(.enabled)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(FirstRunStyle.well, in: .rect(cornerRadius: Radius.well))
                .accessibilityLabel("Backup key")
            HStack(spacing: Space.buttons) {
                CopyButton(title: "Copy", text: backup, secret: true)
                ShareLink(item: backup) { Label("Save…", systemImage: "square.and.arrow.up") }
            }
            .buttonStyle(.glass)
            .padding(.top, 4)
            Spacer()
            FirstRunStyle.primary("Continue") { Task { await model.finishStart() } }
        }
        .padding(.horizontal, FirstRunStyle.side)
        .padding(.bottom, FirstRunStyle.side)
    }
}

// MARK: The code

private struct CodeStep: View {
    @Environment(AppModel.self) private var model
    @State private var code = ""
    @State private var backup = false
    @State private var working = false
    @FocusState private var focused: Bool
    @State private var codeFocused = false

    private var failure: JoinError? { working ? nil : model.joinFailure }

    var body: some View {
        if working {
            JoiningView(waiting: model.waitingForOffer, folder: model.folderPlace?.short) {
                model.cancelJoin()
                working = false
            }
        } else {
            entry
        }
    }

    private var entry: some View {
        VStack(alignment: .leading, spacing: FirstRunStyle.stack) {
            StepBar(step: 2) { model.leaveFolder(startOver: false) }
            FirstRunStyle.headline(backup ? "Enter the backup key" : "Enter the pairing code")
                .padding(.horizontal, FirstRunStyle.textInset)
                .padding(.top, FirstRunStyle.top)
                .accessibilityAddTraits(.isHeader)
            Text(backup
                 ? "Type the 52-character key you saved when you set up sync. Spaces and dashes don't matter."
                 : "On a computer, open Settings › Sync and devices › Devices › Add a device… This will show a code.")
                .font(.system(.subheadline))
                .foregroundStyle(FirstRunStyle.lead)
                .padding(.horizontal, FirstRunStyle.textInset)
            if backup { keyField } else { codeField }
            if let failure, let message = failure.errorDescription {
                HStack(alignment: .top, spacing: Space.rowGap) {
                    Image(systemName: "xmark.circle.fill")
                        .font(FirstRunStyle.statusGlyph)
                        .foregroundStyle(FirstRunStyle.danger)
                    Text(message)
                        .font(.system(.subheadline))
                }
                .padding(.horizontal, FirstRunStyle.textInset)
                .accessibilityElement(children: .combine)
            }
            Button(backup ? "Use a Pairing Code Instead" : "Use the Backup Key Instead") {
                backup.toggle()
                code = ""
                focus()
            }
            .font(.system(.subheadline, weight: .semibold))
            .foregroundStyle(FirstRunStyle.cyan)
            .padding(.horizontal, FirstRunStyle.textInset)
            .frame(minHeight: RowMetrics.target)
            Spacer()
            FirstRunStyle.primary("Join", action: join)
                .disabled(!ready)
        }
        .padding(.horizontal, FirstRunStyle.side)
        .padding(.bottom, FirstRunStyle.side)
        .hidesKeyboard()
        .onAppear { focus() }
    }

    /// Puts the keyboard in whichever field the step shows.
    private func focus() {
        if backup { focused = true } else { codeFocused = true }
    }

    private var bare: String { Codes.bare(code) }
    private var ready: Bool { backup ? bare.count == 52 : bare.count == 12 }

    /// The pairing code in one field, grouped in fours with dashes as the
    /// desktop shows it (`Codes.groupedPairingCode`).
    private var codeField: some View {
        PairingCodeField(code: $code, focused: $codeFocused, onSubmit: { if ready { join() } })
            .codeField(failed: failure != nil)
            .padding(.top, 12)
    }

    /// The backup key in groups of four as it's typed, with a count.
    private var keyField: some View {
        VStack(alignment: .leading, spacing: 6) {
            TextField("", text: $code, axis: .vertical)
                .font(SvalFont.code(.body, .medium))
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .submitLabel(.join)
                .focused($focused)
                .tint(FirstRunStyle.cyan)
                .onChange(of: code) { _, new in
                    let grouped = stride(from: 0, to: Codes.bare(new).count, by: 4).map { start -> String in
                        let characters = Array(Codes.bare(new))
                        return String(characters[start..<min(start + 4, characters.count)])
                    }.joined(separator: " ")
                    if grouped != new { code = grouped }
                }
                .codeField(failed: failure != nil)
                .accessibilityLabel("Backup key")
            Text("\(bare.count) of 52")
                .font(.system(.footnote))
                .foregroundStyle(FirstRunStyle.muted)
                .padding(.horizontal, FirstRunStyle.textInset)
        }
        .padding(.top, 8)
    }

    private func join() {
        working = true
        focused = false
        codeFocused = false
        Task {
            await model.join(code: code)
            working = false
        }
    }
}

/// While the code is tried: the moon with the satellite circling it, and
/// the steps as they pass.
private struct JoiningView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let waiting: Bool
    /// The folder the code is looked for in: a code shown into another
    /// folder never arrives, and only the name tells the two apart.
    let folder: String?
    let onCancel: () -> Void

    var body: some View {
        VStack(spacing: 26) {
            Spacer()
            ZStack {
                MoonGlyph()
                if reduceMotion {
                    Image("satellite").resizable().foregroundStyle(FirstRunStyle.cyan)
                } else {
                    TimelineView(.animation) { context in
                        Image("satellite").resizable()
                            .foregroundStyle(FirstRunStyle.cyan)
                            .rotationEffect(.degrees(context.date.timeIntervalSinceReferenceDate
                                .truncatingRemainder(dividingBy: 2.4) / 2.4 * 360))
                    }
                }
            }
            .frame(width: 96, height: 96)
            .accessibilityHidden(true)
            FirstRunStyle.headline("Joining your folder", size: 28)
                .accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: 2) {
                line(folder.map { "Folder found: \($0)" } ?? "Folder found", done: true)
                line(waiting ? "Waiting for the code to reach this folder" : "Checking the code", done: false)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if waiting {
                Text("Keep Sval open. The code reaches this \(UIDevice.current.model) through the folder you chose. If your other device syncs to a different folder, cancel and choose that folder.")
                    .font(.system(.subheadline))
                    .foregroundStyle(FirstRunStyle.muted)
                    .multilineTextAlignment(.center)
            }
            Spacer()
            Button("Cancel", action: onCancel)
                .font(.system(.body, weight: .semibold))
                .foregroundStyle(FirstRunStyle.cyan)
                .frame(minHeight: RowMetrics.target)
        }
        .padding(.horizontal, 36)
        .padding(.bottom, FirstRunStyle.side)
    }

    private func line(_ text: String, done: Bool) -> some View {
        HStack(spacing: Space.rowGap) {
            if done {
                Image(systemName: "checkmark")
                    .font(FirstRunStyle.statusGlyph.weight(.bold))
                    .foregroundStyle(FirstRunStyle.done)
                    .frame(width: Glyph.slot)
            } else {
                ProgressView().tint(FirstRunStyle.cyan).frame(width: Glyph.slot)
            }
            Text(text)
                .font(.system(.body))
                .foregroundStyle(done ? .white : FirstRunStyle.lead)
        }
        .frame(minHeight: RowMetrics.target)
    }
}

// MARK: Arrival

/// The Workspaces as they're read, with Open for the one to start in. It
/// works before every Workspace has arrived.
private struct ArrivalStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let workspaces = model.workspaces.filter { $0.agent == nil }
        // Until the first pass ends, the list holds only what this device
        // had before it joined.
        let reading = model.lastSynced == nil
        VStack(alignment: .leading, spacing: 10) {
            FirstRunStyle.headline("You're in.", size: 40)
                .padding(.horizontal, FirstRunStyle.textInset)
                .padding(.top, 60)
                .accessibilityAddTraits(.isHeader)
            Text(reading ? "Reading your Workspaces from the folder…" : "Your Workspaces are arriving from the folder.")
                .font(.system(.body))
                .foregroundStyle(FirstRunStyle.lead)
                .padding(.horizontal, FirstRunStyle.textInset)
                .padding(.bottom, 12)
            if workspaces.isEmpty {
                ProgressView().tint(FirstRunStyle.cyan).frame(maxWidth: .infinity)
            } else {
                List {
                    Section {
                        ForEach(workspaces, id: \.id) { workspace in
                            row(workspace)
                        }
                        if reading {
                            HStack(spacing: Space.rowGap) {
                                ProgressView().tint(FirstRunStyle.cyan).frame(width: Tile.heading)
                                Text("Reading the folder…")
                                    .font(.system(.body))
                                    .foregroundStyle(FirstRunStyle.lead)
                            }
                            .frame(minHeight: RowMetrics.chooser)
                        }
                    }
                    .listRowBackground(FirstRunStyle.field)
                }
                .scrollContentBackground(.hidden)
                    .scrollEdgeFade()
            }
            Spacer()
            // Sval starts on this phone's own Workspace, made once the
            // folder is read (14l).
            FirstRunStyle.primary("Start Browsing") {
                if let own = model.ownWorkspace { model.browser.showWorkspace(own.id) }
                model.welcoming = false
            }
            .disabled(model.ownWorkspace == nil)
        }
        .padding(.horizontal, FirstRunStyle.side)
        .padding(.bottom, FirstRunStyle.side)
    }

    private func row(_ workspace: OutlineRow) -> some View {
        let count = model.tabs(in: workspace.id).count
        return HStack(spacing: Space.rowGap) {
            WorkspaceTile(workspace: workspace, size: Tile.heading)
            VStack(alignment: .leading, spacing: Space.lines) {
                Text(WorkspaceTile.name(workspace))
                    .font(.system(.body, weight: .medium))
                    .lineLimit(1)
                if workspace.id == model.ownWorkspace?.id {
                    Text("This device")
                        .font(.system(.footnote))
                        .foregroundStyle(FirstRunStyle.muted)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Text(count == 1 ? "1 tab" : "\(count) tabs")
                .font(.system(.subheadline))
                .monospacedDigit()
                .foregroundStyle(FirstRunStyle.muted)
            Image(systemName: "checkmark")
                .font(FirstRunStyle.statusGlyph.weight(.bold))
                .foregroundStyle(FirstRunStyle.done)
        }
        .frame(minHeight: RowMetrics.chooser)
        .accessibilityElement(children: .combine)
    }
}

// MARK: The default browser

/// First run's last step. iOS lets only the user choose the default
/// browser, in Settings › Apps › Sval › Default Browser App, so Open
/// Settings takes them to Sval's page there.
private struct DefaultBrowserStep: View {
    @Environment(AppModel.self) private var model
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 28) {
                Image("app-icon")
                    .resizable()
                    .frame(width: 112, height: 112)
                    .clipShape(.rect(cornerRadius: 26))
                    .shadow(color: Color(hex: Palette.neon, opacity: 0.35), radius: 30)
                    .accessibilityHidden(true)
                FirstRunStyle.headline("Make Sval your default browser.", size: 40)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                Text("In iOS Settings, tap Default Browser App, then Sval, so links you tap in other apps open in Sval.")
                    .font(.system(.body))
                    .foregroundStyle(FirstRunStyle.lead)
                    .multilineTextAlignment(.center)
            }
            .frame(maxHeight: .infinity)
            VStack(spacing: 14) {
                FirstRunStyle.primary("Open Settings") {
                    model.offeringDefaultBrowser = false
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
                Button("Not Now") { model.offeringDefaultBrowser = false }
                    .foregroundStyle(FirstRunStyle.cyan)
                    .frame(minHeight: RowMetrics.target)
            }
        }
        .padding(.horizontal, 28)
        .padding(.bottom, FirstRunStyle.side)
    }
}

/// What went wrong on a first run step: its title, and what to try.
private struct WarningBox: View {
    let title: String
    let detail: String

    var body: some View {
        HStack(alignment: .top, spacing: Space.rowGap) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(FirstRunStyle.statusGlyph)
                .foregroundStyle(FirstRunStyle.warning)
            VStack(alignment: .leading, spacing: Space.lines) {
                Text(title).font(.system(.subheadline, weight: .semibold))
                if !detail.isEmpty {
                    Text(detail)
                        .font(.system(.subheadline))
                        .foregroundStyle(FirstRunStyle.lead)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .well(FirstRunStyle.warning.opacity(0.10), edge: FirstRunStyle.warning.opacity(0.30), radius: Radius.well)
        .accessibilityElement(children: .combine)
    }
}

private extension View {
    /// A field for a pairing code or a backup key: mono text in first
    /// run's deep well, ringed in the accent, or in red once it failed.
    func codeField(failed: Bool) -> some View {
        padding(.horizontal, 16)
            .padding(.vertical, 14)
            .well(FirstRunStyle.well, edge: failed ? FirstRunStyle.danger : FirstRunStyle.cyan, radius: Radius.well,
                  lineWidth: 2)
    }
}

/// The pairing code's field, which regroups the code in the same call that
/// takes each keystroke or paste
/// (`textField(_:shouldChangeCharactersIn:replacementString:)`). SwiftUI's
/// `TextField` has no hook that runs before an edit lands, and a regroup
/// that replaces the field's text after an edit drops keys that arrive
/// while it does. SwiftUI puts its keyboard bar over its own fields
/// alone, so this field carries its own Hide Keyboard button.
private struct PairingCodeField: UIViewRepresentable {
    @Binding var code: String
    @Binding var focused: Bool
    let onSubmit: () -> Void

    func makeUIView(context: Context) -> CodeTextField {
        let field = CodeTextField()
        field.delegate = context.coordinator
        field.font = Self.font
        field.adjustsFontForContentSizeCategory = true
        field.textAlignment = .center
        field.tintColor = UIColor(FirstRunStyle.cyan)
        field.attributedPlaceholder = NSAttributedString(
            string: "XXXX-XXXX-XXXX",
            attributes: [.foregroundColor: UIColor(FirstRunStyle.prompt), .font: Self.font])
        field.keyboardType = .asciiCapable
        field.autocapitalizationType = .allCharacters
        field.autocorrectionType = .no
        field.spellCheckingType = .no
        field.smartDashesType = .no
        field.smartInsertDeleteType = .no
        field.returnKeyType = .join
        field.accessibilityLabel = "Pairing code"
        field.setContentHuggingPriority(.defaultLow, for: .horizontal)
        field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        field.setContentHuggingPriority(.required, for: .vertical)
        field.inputAccessoryView = Self.keyboardBar(for: field)
        return field
    }

    func updateUIView(_ field: CodeTextField, context: Context) {
        context.coordinator.parent = self
        if field.text != code { field.text = code }
        field.wantsFocus = focused
        if focused, !field.isFirstResponder, field.window != nil {
            field.becomeFirstResponder()
        } else if !focused, field.isFirstResponder {
            field.resignFirstResponder()
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(parent: self) }

    /// JetBrains Mono semibold at the Title 2 size, as `SvalFont.code`
    /// gives SwiftUI, scaled with Dynamic Type. The face is one variable
    /// font, so the weight is its `wght` axis.
    private static var font: UIFont {
        let weight = 0x7767_6874 // 'wght'
        let descriptor = UIFontDescriptor(fontAttributes: [
            .family: "JetBrains Mono",
            UIFontDescriptor.AttributeName(rawValue: kCTFontVariationAttribute as String): [weight: 600],
        ])
        let size = SvalFont.size(of: .title2)
        return UIFontMetrics(forTextStyle: .title2).scaledFont(for: UIFont(descriptor: descriptor, size: size))
    }

    /// The bar over the keyboard with Hide Keyboard, as `HidesKeyboard`
    /// puts over SwiftUI's fields.
    private static func keyboardBar(for field: UITextField) -> UIToolbar {
        let bar = UIToolbar()
        let hide = UIBarButtonItem(image: UIImage(systemName: "keyboard.chevron.compact.down"),
                                   primaryAction: UIAction { [weak field] _ in field?.resignFirstResponder() })
        hide.accessibilityLabel = "Hide Keyboard"
        bar.items = [.flexibleSpace(), hide]
        bar.sizeToFit()
        return bar
    }

    final class Coordinator: NSObject, UITextFieldDelegate {
        var parent: PairingCodeField
        init(parent: PairingCodeField) { self.parent = parent }

        func textField(_ field: UITextField, shouldChangeCharactersIn range: NSRange,
                       replacementString string: String) -> Bool {
            let text = (field.text ?? "") as NSString
            let edited = text.replacingCharacters(in: range, with: string)
            let (grouped, caret) = Codes.groupedPairingCode(edited, caret: range.location + string.utf16.count)
            field.text = grouped
            if let position = field.position(from: field.beginningOfDocument, offset: caret) {
                field.selectedTextRange = field.textRange(from: position, to: position)
            }
            parent.code = grouped
            return false
        }

        func textFieldShouldReturn(_ field: UITextField) -> Bool {
            parent.onSubmit()
            return false
        }

        func textFieldDidBeginEditing(_ field: UITextField) {
            if !parent.focused { parent.focused = true }
        }

        func textFieldDidEndEditing(_ field: UITextField) {
            if parent.focused { parent.focused = false }
        }
    }
}

/// The pairing code's text field, which takes the keyboard once it is in a
/// window when its step asked for it before then.
private final class CodeTextField: UITextField {
    var wantsFocus = false

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if wantsFocus, window != nil, !isFirstResponder { becomeFirstResponder() }
    }
}
