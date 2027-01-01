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

    /// The folder steps' place, kept here so Back from a chosen folder
    /// returns to the folder choices.
    @State private var folderStep: FolderSteps.Step = .welcome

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
                            case .chooseFolder: FolderSteps(step: $folderStep)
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
            .footClearsKeyboard()
        }
        .foregroundStyle(.white)
        .preferredColorScheme(.dark)
        // Leaving a folder before it syncs goes back to the folder choices,
        // and leaving one that synced starts setup again.
        .onChange(of: model.stage) { old, new in
            guard new == .chooseFolder else { return }
            folderStep = old == .ready ? .welcome : .choose
        }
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

    /// A step's headline, `top` below what is above it.
    static func title(_ text: String, size: CGFloat = 30, top: CGFloat = FirstRunStyle.top) -> some View {
        headline(text, size: size)
            .padding(.horizontal, textInset)
            .padding(.top, top)
            .accessibilityAddTraits(.isHeader)
    }

    /// Text in the lead colour: what a page says under its headline.
    static func lead(_ text: String, font: Font = .system(.body)) -> some View {
        Text(text)
            .font(font)
            .foregroundStyle(lead)
    }

    /// A step's lead text, inset as its headline is.
    static func stepLead(_ text: String, font: Font = .system(.body)) -> some View {
        lead(text, font: font)
            .padding(.horizontal, textInset)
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
        .glassProminentButtonStyle()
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
                    BackButton(action: onBack)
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

/// First run's Back, at the top leading corner of a page.
private struct BackButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 2) {
                Image(systemName: "chevron.left").font(.system(.title3, weight: .semibold))
                Text("Back").font(.system(.body))
            }
            .foregroundStyle(FirstRunStyle.cyan)
            .frame(minHeight: RowMetrics.target)
        }
        // The browser under setup has a Back of its own.
        .accessibilityIdentifier("first-run-back")
    }
}

/// A step's page: Back and the dots over the step's parts, within the
/// step's margins.
private struct FirstRunStep<Content: View>: View {
    let step: Int
    let onBack: (() -> Void)?
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: FirstRunStyle.stack) {
            StepBar(step: step, onBack: onBack)
            content
        }
        .padding(.horizontal, FirstRunStyle.side)
        .padding(.bottom, FirstRunStyle.side)
    }
}

/// A page that opens or ends first run: Sval's mark over a large
/// headline and its lead, centred, with the page's buttons at the foot
/// and the one that skips the page last.
private struct FirstRunHero<Headline: View, Foot: View>: View {
    var lead: String?
    let skip: String
    let onSkip: () -> Void
    var onBack: (() -> Void)?
    @ViewBuilder let headline: Headline
    @ViewBuilder let foot: Foot

    var body: some View {
        VStack(spacing: 0) {
            if let onBack {
                // The hero's margin is a step's and its step bar's
                // inset together, so Back lines up with a step's.
                HStack {
                    BackButton(action: onBack)
                    Spacer()
                }
                .frame(minHeight: RowMetrics.target)
            }
            VStack(spacing: 28) {
                Image("mark")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 144, height: 144)
                    .shadow(color: Color(hex: Palette.neon, opacity: 0.35), radius: 30)
                    .accessibilityHidden(true)
                headline
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                if let lead {
                    FirstRunStyle.lead(lead)
                        .multilineTextAlignment(.center)
                }
            }
            .frame(maxHeight: .infinity)
            VStack(spacing: 14) {
                foot
                Button(skip, action: onSkip)
                    .foregroundStyle(FirstRunStyle.cyan)
                    .frame(minHeight: RowMetrics.target)
            }
        }
        .padding(.horizontal, 28)
        .padding(.bottom, FirstRunStyle.side)
        .accessibilityAction(.escape) { onBack?() }
    }
}

// MARK: The folder

private struct FolderSteps: View {
    @Environment(AppModel.self) private var model
    enum Step: Equatable { case welcome, choose, cloud(CloudAccount), server, webDav(CloudService) }
    @Binding var step: Step
    @State private var picking = false

    var body: some View {
        Group {
            switch step {
            case .welcome: welcome
            case .choose: choose
            case .cloud(let account): CloudStep(account: account) { step = .choose }
            case .server: ServerStep { step = .choose }
            case .webDav(let service): WebDavStep(service: service) { step = .choose }
            }
        }
        .animation(Motion.overlay, value: step)
        .fileImporter(isPresented: $picking, allowedContentTypes: [.folder]) { result in
            switch result {
            case .success(let url): Task { await model.chooseFolder(url) }
            case .failure(let error): model.message = error.userMessage(or: AppModel.openFailedText)
            }
        }
    }

    private var welcome: some View {
        FirstRunHero(
            lead: "Sval syncs tabs through any folder your devices can all reach, such as iCloud Drive, a Dropbox folder, or an SMB share.",
            skip: "Use Without Syncing",
            // Sval browses without a folder, so setup can wait.
            onSkip: {
                model.message = nil
                model.settingUp = false
            }
        ) {
            FirstRunStyle.headline("Your tabs follow you to every device", size: 40)
        } foot: {
            FirstRunStyle.primary("Set Up Sync") { step = .choose }
        }
    }

    private var choose: some View {
        FirstRunStep(step: 0, onBack: { step = .welcome }) {
            FirstRunStyle.title("Choose a sync folder")
            FirstRunStyle.stepLead("If you use Sval elsewhere, pick the folder your other devices are syncing to.")
                .padding(.bottom, 14)
            List {
                // iCloud Drive and Other folder both open the system's
                // folder picker. The app has no iCloud
                // container entitlement, so it holds no URL in iCloud Drive
                // for `fileDialogDefaultDirectory` to start at.
                Section {
                    option(.serviceSymbol("icloud.fill"), title: "iCloud Drive") { picking = true }
                    option(.logo("service-dropbox"), title: "Dropbox") { step = .cloud(.dropbox) }
                    option(.serviceGlyph("service-onedrive"), title: "OneDrive") { step = .cloud(.oneDrive) }
                    option(.serviceGlyph("service-googledrive"), title: "Google Drive") { step = .cloud(.googleDrive) }
                    option(.logo("service-nextcloud"), title: "Nextcloud") { step = .webDav(.nextcloud) }
                    option(.symbol("server.rack"), title: "SMB share") { step = .server }
                    option(.symbol("externaldrive"), title: "WebDAV server") { step = .webDav(.webDav) }
                    option(.symbol("folder"), title: "Other folder") { picking = true }
                }
                .listRowBackground(FirstRunStyle.field)
            }
            .scrollContentBackground(.hidden)
            .scrollBounceBehavior(.basedOnSize)
            .scrollEdgeFade()
            if let message = model.message {
                WarningBox(title: message, detail: "")
            }
        }
    }

    /// A folder choice's tile: a service's logo that is a tile of its own,
    /// as Dropbox's tab is, or for a service that publishes no logo for
    /// apps, a symbol in the system blue on white. A logo with no tile of
    /// its own, as OneDrive's and Google Drive's, is on white too. Any other
    /// choice is a symbol on Sval's gradient.
    private enum OptionTile {
        case logo(String)
        case serviceSymbol(String)
        case serviceGlyph(String)
        case symbol(String)
    }

    @ViewBuilder private func tile(_ tile: OptionTile) -> some View {
        let shape = RoundedRectangle(cornerRadius: Radius.tile(48))
        switch tile {
        case .logo(let name):
            Image(name)
                .resizable()
                .frame(width: 48, height: 48)
                .clipShape(shape)
        case .serviceSymbol(let name):
            Image(systemName: name)
                .font(.system(size: 22, weight: .medium))
                .foregroundStyle(.blue)
                .frame(width: 48, height: 48)
                .background(.white, in: shape)
        case .serviceGlyph(let name):
            Image(name)
                .resizable()
                .scaledToFit()
                .frame(width: 32, height: 32)
                .frame(width: 48, height: 48)
                .background(.white, in: shape)
        case .symbol(let name):
            Image(systemName: name)
                .font(.system(size: 22, weight: .medium))
                .foregroundStyle(.white)
                .frame(width: 48, height: 48)
                .background(LinearGradient(colors: [Color(hex: 0x2FD0FF), Color(hex: 0x1557E0)],
                                           startPoint: .top, endPoint: .bottom),
                            in: shape)
        }
    }

    private func option(_ icon: OptionTile, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: Space.rowGap) {
                tile(icon)
                Text(title)
                    .font(.system(.body, weight: .semibold))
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
    @State private var username = ""
    @State private var password = ""
    @State private var working = false
    @State private var failure: Error?
    @State private var triedHost = ""
    /// The share, once the server has let Sval in, and where it is.
    @State private var browser: (any FolderBrowser)?
    @State private var location: SmbLocation?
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
            case .Other, .DropboxSignIn, .DropboxUnreachable, .CloudSignIn, .CloudUnreachable, .CloudSettingUp: .none
            }
        case let error as SyncError where error == .notASvalFolder: .folder
        default: .none
        }
    }

    var body: some View {
        if let browser, let location {
            FolderChooser(title: "Choose a folder on \(location.host)", top: [location.host, location.share], browser: browser, onBack: { self.browser = nil }) { path in
                var chosen = location
                chosen.path = path
                let failure = await model.connectSmb(chosen)
                model.message = nil
                return failure
            }
        } else {
            form
        }
    }

    private var form: some View {
        FirstRunStep(step: 1, onBack: onBack) {
            Form {
                Section {
                    field("Server", "192.168.1.20", text: $host, mono: true, ringed: ring == .host)
                        .keyboardType(.URL)
                        .focused($serverFocused)
                    field("Share", "Home", text: $share, ringed: ring == .folder)
                } header: {
                    FormHeadline(title: "Connect to an SMB share") {
                        if let failure { problem(failure) }
                    }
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
                    Text("Sval keeps the password encrypted on this device.")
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
        case .host: ("Can't reach \(triedHost)", "Check that the server is on and this device is on the same network.")
        case .signIn: ("\(triedHost) didn't accept that user name and password.", "")
        default: (shareProblem(error), "")
        }
        return WarningBox(title: title, detail: detail)
    }

    /// The form names a share and no folder.
    private func shareProblem(_ error: Error) -> String {
        switch error as? ConnectorError {
        case .NotFound: "Sval can't find that share."
        case .AccessDenied: "This account can't open that share."
        default: error.userMessage(or: "Sval couldn't open that share. Try again.")
        }
    }

    /// Signs in to the server and opens the share, for its folder to be
    /// chosen.
    private func connect() {
        working = true
        failure = nil
        triedHost = host.trimmingCharacters(in: .whitespaces)
        let location = SmbLocation(
            host: triedHost,
            share: share.trimmingCharacters(in: .whitespaces),
            path: "", username: username, password: password)
        Task {
            defer { working = false }
            do {
                browser = try await Task.detached { try SmbFolder.connect(location: location) }.value
                self.location = location
            } catch {
                Diagnostics.log("smb: connect failed \(Diagnostics.name(error))")
                failure = error
            }
        }
    }
}

/// Where a WebDAV server is and the sign-in for it, or where a Nextcloud is,
/// whose own page asks for the sign-in. What was typed stays when it fails.
private struct WebDavStep: View {
    @Environment(AppModel.self) private var model
    /// `.nextcloud` or `.webDav`.
    let service: CloudService
    let onBack: () -> Void

    @State private var address = ""
    @State private var username = ""
    @State private var password = ""
    @State private var working = false
    @State private var problem: Problem?
    /// The server's folders, once it has let Sval in, and where they are.
    @State private var browser: (any FolderBrowser)?
    @State private var top: WebDavLocation?
    @FocusState private var addressFocused: Bool

    private struct Problem {
        enum Ring { case none, address, signIn }
        var title: String
        var detail = ""
        var ring = Ring.none
    }

    private var nextcloud: Bool { service == .nextcloud }

    var body: some View {
        if let browser, let top {
            FolderChooser(
                title: nextcloud ? "Choose a Nextcloud folder" : "Choose a folder on \(top.host)",
                top: top.topNames + top.folders, browser: browser, onBack: { self.browser = nil }
            ) { path in
                var chosen = top
                chosen.path = [top.path, path].filter { !$0.isEmpty }.joined(separator: "/")
                return await model.connectWebDav(chosen)
            }
        } else {
            form
        }
    }

    private var form: some View {
        FirstRunStep(step: 1, onBack: onBack) {
            Form {
                Section {
                    TextField("", text: $address, prompt: Text(nextcloud ? "cloud.example.com" : "nas.example.com/webdav")
                        .foregroundStyle(FirstRunStyle.prompt))
                        .font(SvalFont.code(.body))
                        .keyboardType(.URL)
                        .focused($addressFocused)
                        .modifier(FieldRow(label: "Server", ringed: problem?.ring == .address))
                } header: {
                    FormHeadline(title: nextcloud ? "Connect to Nextcloud" : "Connect to a WebDAV server") {
                        if let problem { WarningBox(title: problem.title, detail: problem.detail) }
                    }
                }
                .listRowBackground(FirstRunStyle.field)
                if !nextcloud { signIn }
            }
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .scrollEdgeFade()
            .hidesKeyboard()
            FirstRunStyle.primary(problem == nil ? "Connect" : "Try Again", busy: working, action: connect)
                .disabled(working || address.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .textInputAutocapitalization(.never)
        .autocorrectionDisabled()
        .onAppear { if address.isEmpty { addressFocused = true } }
    }

    private var signIn: some View {
        Section {
            TextField("", text: $username)
                .textContentType(.username)
                .modifier(FieldRow(label: "User name", ringed: problem?.ring == .signIn))
            SecureField("", text: $password)
                .textContentType(.password)
                .modifier(FieldRow(label: "Password", ringed: problem?.ring == .signIn))
        } header: {
            SectionCaption("Sign in", color: FirstRunStyle.muted)
        } footer: {
            Text("Sval keeps the password encrypted on this device.")
                .font(.system(.footnote))
                .foregroundStyle(FirstRunStyle.muted)
        }
        .listRowBackground(FirstRunStyle.field)
    }

    private func connect() {
        guard let at = serverAddress(typed: address) else {
            problem = Problem(title: "The server address isn't valid.", ring: .address)
            return
        }
        working = true
        problem = nil
        let typed = WebDavLocation(service: .webDav, host: at.host, path: at.path, username: username, password: password)
        Task {
            defer { working = false }
            do {
                // A sign-in given up leaves the form as it was.
                guard let location = nextcloud ? try await NextcloudPage.signIn(at) : typed else { return }
                browser = try await Task.detached { try CloudFolder.connectWebDav(location: location) }.value
                top = location
                Diagnostics.log("webdav: signed in")
            } catch {
                Diagnostics.log("webdav: connect failed \(Diagnostics.name(error))")
                problem = said(of: error, host: at.host)
            }
        }
    }

    private func said(of error: Error, host: String) -> Problem {
        switch error as? ConnectorError {
        case .Unreachable, .CloudUnreachable:
            Problem(title: "Can't reach \(host) over HTTPS", detail: "Check the server address and this device's network connection.", ring: .address)
        case .SignIn:
            Problem(title: "\(host) didn't accept that user name and password.", ring: .signIn)
        case .NotFound where nextcloud:
            Problem(title: "Sval can't find a Nextcloud at \(host).", detail: "Check the server address.", ring: .address)
        case .Other where nextcloud:
            Problem(title: "Sval couldn't sign in to Nextcloud.")
        case .NotFound, .Other:
            Problem(title: "Sval can't open a WebDAV folder at the address you entered.", detail: "Check the server address.", ring: .address)
        case .AccessDenied:
            Problem(title: "This account can't open the files on \(host).", ring: .signIn)
        default:
            Problem(title: error.userMessage(or: AppModel.openFailedText))
        }
    }
}

/// A Nextcloud's own sign-in page, in the system's sign-in sheet. The page
/// never sends the user back: the server is asked until the user has allowed
/// Sval, and the sheet is closed then.
@MainActor
private final class NextcloudPage: NSObject, ASWebAuthenticationPresentationContextProviding {
    /// How long Sval waits between asking.
    private static let askEvery: Duration = .seconds(2)

    /// Signs in to the Nextcloud at `address`. Nil when the user closes the
    /// page.
    static func signIn(_ address: ServerAddress) async throws -> WebDavLocation? {
        let begun = try await Task.detached { try NextcloudSignIn.begin(address: address) }.value
        guard let url = URL(string: begun.page()) else { throw ConnectorError.NotFound }
        let page = NextcloudPage()
        var closed = false
        let session = ASWebAuthenticationSession(url: url, callbackURLScheme: nil) { _, _ in
            Task { @MainActor in closed = true }
        }
        session.presentationContextProvider = page
        guard session.start() else { throw ConnectorError.CloudSignIn(service: .nextcloud) }
        defer { session.cancel() }
        while true {
            // Asked once more after the page closes: the user may close it
            // as soon as they have allowed Sval.
            let last = closed
            // Nothing answered while the device changes networks, say, is
            // asked again.
            let account = try? await Task.detached { try begun.finished() }.value
            if let account { return account }
            if last { return nil }
            try await Task.sleep(for: askEvery)
        }
    }

    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        return scenes.compactMap(\.keyWindow).first ?? ASPresentationAnchor()
    }
}

/// Signs in to a cloud provider, then has the user choose the folder there
/// their computers sync through. Sval reaches the provider through its API,
/// so any folder the desktop picked can be chosen.
private struct CloudStep: View {
    @Environment(AppModel.self) private var model
    @Environment(\.webAuthenticationSession) private var webAuthenticationSession
    let account: CloudAccount
    let onBack: () -> Void

    @State private var token: String?
    @State private var browser: (any FolderBrowser)?
    @State private var working = false
    @State private var failure: Error?

    var body: some View {
        if let browser, let token {
            FolderChooser(title: "Choose a \(account.name) folder", top: [account.name], browser: browser,
                          noneAtTop: account == .googleDrive ? "No folders yet. \(account.access)" : "No folders",
                          onBack: onBack) { path in
                await model.connect(account, root: path, token: token)
            }
        } else {
            FirstRunStep(step: 1, onBack: onBack) { signIn }
        }
    }

    private var signIn: some View {
        VStack(alignment: .leading, spacing: FirstRunStyle.stack) {
            FirstRunStyle.title("Sign in to \(account.name)")
            FirstRunStyle.stepLead(account.access)
            if let failure {
                WarningBox(title: failure.userMessage(or: "Sval couldn't sign in to \(account.name). Try again."), detail: "")
            }
            Spacer()
            FirstRunStyle.primary("Sign In", busy: working, action: startSignIn)
                .disabled(working)
        }
    }

    private func startSignIn() {
        working = true
        failure = nil
        Task {
            defer { working = false }
            let account = account
            do {
                let begun = try account.begin()
                guard let url = URL(string: begun.url) else { return }
                let back = try await webAuthenticationSession.authenticate(
                    using: url, callbackURLScheme: account.scheme)
                let items = URLComponents(url: back, resolvingAgainstBaseURL: false)?.queryItems ?? []
                guard begun.state == nil || items.first(where: { $0.name == "state" })?.value == begun.state,
                      let code = items.first(where: { $0.name == "code" })?.value else {
                    Diagnostics.log("cloud: sign-in returned no code")
                    return
                }
                let token = try await Task.detached {
                    try account.finish(verifier: begun.verifier, code: code)
                }.value
                let folder = try await Task.detached {
                    try account.browser(token: token)
                }.value
                self.token = token
                browser = folder
                Diagnostics.log("cloud: signed in")
            } catch ASWebAuthenticationSessionError.canceledLogin {
                Diagnostics.log("cloud: sign-in cancelled")
            } catch {
                Diagnostics.log("cloud: sign-in failed \(Diagnostics.name(error))")
                failure = error
            }
        }
    }
}

/// Lists the folders of a cloud provider or a server's share, to choose or
/// make the one to sync through.
private struct FolderChooser: View {
    let title: String
    /// Where the browser's root is, as the line over the list names it.
    let top: [String]
    let browser: any FolderBrowser
    /// What the list says when the root holds no folder.
    var noneAtTop = "No folders"
    let onBack: () -> Void
    /// Connects to the folder at a path, and says why it couldn't.
    let choose: (String) async -> Error?

    /// The folder shown, by its path there. Empty is the root.
    @State private var path = ""
    @State private var folders: [String] = []
    /// What the list says is under way, in the folders' place.
    @State private var working: String?
    @State private var failure: Error?
    /// New Folder's alert, and the name typed in it.
    @State private var naming = false
    @State private var newName = ""
    /// The folder just made, for the list to scroll to.
    @State private var shown: String?
    /// Whether what failed was making a folder.
    @State private var makeFailed = false
    /// The folder whose listing failed, for Try Again.
    @State private var unlisted: String?

    var body: some View {
        FirstRunStep(step: 1, onBack: back) {
            VStack(alignment: .leading, spacing: FirstRunStyle.stack) {
                FirstRunStyle.title(title)
                HStack(spacing: Space.rowGap) {
                    FirstRunStyle.stepLead((top + path.split(separator: "/").map(String.init)).joined(separator: " › "),
                                           font: .system(.subheadline, weight: .medium))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Button("New Folder…") {
                        newName = "Sval"
                        naming = true
                    }
                    .foregroundStyle(FirstRunStyle.cyan)
                    .frame(minHeight: RowMetrics.target)
                    .padding(.trailing, FirstRunStyle.textInset)
                    .disabled(working != nil)
                    .opacity(working == nil ? 1 : Dim.disabled)
                }
                if let failure {
                    WarningBox(title: problem(failure), detail: "")
                }
                ScrollViewReader { list in
                    List {
                        Section {
                            if let working {
                                VStack(spacing: Space.rowGap) {
                                    ProgressView().tint(FirstRunStyle.cyan)
                                    line(working)
                                }
                                .frame(maxWidth: .infinity, minHeight: RowMetrics.chooser)
                                .accessibilityElement(children: .combine)
                            } else {
                                rows
                            }
                        }
                        .listRowBackground(FirstRunStyle.field)
                    }
                    .scrollContentBackground(.hidden)
                    .scrollEdgeFade()
                    .onChange(of: shown) {
                        if let shown { list.scrollTo(shown, anchor: .center) }
                    }
                }
                FirstRunStyle.primary("Use This Folder", action: use)
                    .disabled(working != nil)
            }
        }
        .alert("New Folder", isPresented: $naming) {
            TextField("Folder name", text: $newName)
                .selectsAllWhenEditing(newName)
            Button("Cancel", role: .cancel) {}
            Button("Create", action: makeFolder)
                .disabled(newName.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .onAppear { load("") }
    }

    private func problem(_ error: Error) -> String {
        if makeFailed, case .AccessDenied? = error as? ConnectorError {
            return "\(top[0]) doesn't let Sval make the folder."
        }
        return error.userMessage(or: makeFailed ? AppModel.makeFailedText : AppModel.openFailedText)
    }

    private func line(_ text: String) -> some View {
        Text(text)
            .font(.system(.subheadline))
            .foregroundStyle(FirstRunStyle.muted)
    }

    @ViewBuilder private var rows: some View {
        if let unlisted {
            Button { load(unlisted) } label: {
                Label("Try Again", systemImage: "arrow.clockwise")
                    .foregroundStyle(FirstRunStyle.cyan)
                    .frame(maxWidth: .infinity, minHeight: RowMetrics.target, alignment: .leading)
                    .contentShape(.rect)
            }
        } else if folders.isEmpty {
            line(path.isEmpty ? noneAtTop : "No folders")
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, minHeight: RowMetrics.chooser)
        }
        ForEach(folders, id: \.self) { folder in
            Button { load(folder) } label: {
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

    /// Back goes up a folder while there is one to go up to.
    private func back() {
        if path.isEmpty {
            onBack()
        } else {
            load(String(path[..<(path.lastIndex(of: "/") ?? path.startIndex)]))
        }
    }

    /// Lists the folders in `directory`, scrolled to `made` when it is there.
    private func load(_ directory: String, showing made: String? = nil) {
        let browser = browser
        working = "Loading…"
        failure = nil
        makeFailed = false
        unlisted = nil
        Task {
            defer { working = nil }
            do {
                folders = try await Task.detached { try browser.folders(directory: directory) }.value
                path = directory
                shown = made
            } catch {
                Diagnostics.log("folders: listing failed \(Diagnostics.name(error))")
                unlisted = directory
                failure = error
            }
        }
    }

    /// Makes the folder named in the one shown, which stays open with the
    /// new folder scrolled to in its list.
    private func makeFolder() {
        let browser = browser
        let name = newName.trimmingCharacters(in: .whitespaces)
        let made = path.isEmpty ? name : "\(path)/\(name)"
        working = "Creating “\(name)”…"
        failure = nil
        Task {
            do {
                try await Task.detached { try browser.makeFolder(path: made) }.value
                load(path, showing: made)
            } catch {
                Diagnostics.log("folders: making one failed \(Diagnostics.name(error))")
                makeFailed = true
                failure = error
                working = nil
            }
        }
    }

    private func use() {
        working = "Connecting to \(top[0])…"
        failure = nil
        makeFailed = false
        Task {
            failure = await choose(path)
            working = nil
        }
    }
}

/// A form's headline, with what went wrong under it. It is its first
/// section's header, since a form clips a section's rows to the section's
/// rounded corners, which would cut the warning's own.
private struct FormHeadline<Warning: View>: View {
    let title: String
    @ViewBuilder let warning: Warning

    var body: some View {
        VStack(alignment: .leading, spacing: FirstRunStyle.stack) {
            FirstRunStyle.headline(title)
                .accessibilityAddTraits(.isHeader)
            warning
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, FirstRunStyle.top)
        .padding(.bottom, FirstRunStyle.stack)
        .textCase(nil)
        .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 0, trailing: 4))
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

/// The chosen folder holds no Sval data: this device can be the first
/// in it. Once started, the sync key's backup shows, to keep.
private struct StartStep: View {
    @Environment(AppModel.self) private var model

    /// Whether the folder is looked in again while the step shows
    /// (`AppModel.recheckPickedFolder`).
    private var checking: Bool {
        if case .files = model.source { true } else { false }
    }

    var body: some View {
        if let key = model.startedKey {
            BackupStep(backup: Codes.backup(of: key))
        } else {
            start
        }
    }

    private var start: some View {
        FirstRunStep(step: 2, onBack: { model.leaveFolder(startOver: false) }) {
            FirstRunStyle.title("Start syncing in this folder?")
            FirstRunStyle.stepLead("This folder has no Sval data yet. Start syncing here, then pick the same folder on your other devices.",
                                   font: .system(.subheadline))
            if let message = model.message {
                WarningBox(title: message, detail: "")
            }
            Spacer()
            if checking {
                HStack(spacing: Space.rowGap) {
                    ProgressView().tint(FirstRunStyle.cyan)
                    FirstRunStyle.lead("Checking the folder for Sval data…", font: .system(.subheadline))
                }
                .padding(.horizontal, FirstRunStyle.textInset)
                .accessibilityElement(children: .combine)
            }
            FirstRunStyle.primary("Start Syncing") { model.startSync() }
        }
        // The look stops as the step goes: on Start Syncing, on Back, or
        // once Sval's data arrives.
        .task(id: checking) {
            guard checking else { return }
            while true {
                do { try await Task.sleep(for: AppModel.recheckInterval) } catch { return }
                await model.recheckPickedFolder()
            }
        }
    }
}

/// The new sync key's backup (key-storage spec, "Backup and recovery"),
/// as the desktop shows it when it starts a sync.
private struct BackupStep: View {
    @Environment(AppModel.self) private var model
    let backup: String

    var body: some View {
        FirstRunStep(step: 2, onBack: { model.leaveStart() }) {
            FirstRunStyle.title("Save your backup key")
            FirstRunStyle.stepLead("Keep the backup key in your password manager, so a new device can still open your synced tabs if you lose this device.",
                                   font: .system(.subheadline))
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
            .glassButtonStyle()
            .padding(.top, 4)
            Spacer()
            FirstRunStyle.primary("Continue") { Task { await model.finishStart() } }
        }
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
        FirstRunStep(step: 2, onBack: { model.leaveFolder(startOver: false) }) {
            FirstRunStyle.title(backup ? "Enter the backup key" : "Enter the pairing code")
            FirstRunStyle.stepLead(
                backup
                    ? "Type the key you saved when you first set up sync."
                    : "On another device that is syncing to this folder, go to Settings › Sync and devices › Devices and choose Add a device… to get a code.",
                font: .system(.subheadline))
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
                line(waiting ? "Waiting for your other device to answer" : "Checking the code", done: false)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if waiting {
                Text("Keep Sval open on both devices. If nothing happens, check that your other device is syncing to the same folder.")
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
    /// Direct sync's answer, preset on as every first-run answer is, and
    /// kept by Start Browsing.
    @State private var syncsDirectly = true

    var body: some View {
        let workspaces = model.workspaces.filter { $0.agent == nil }
        // Until the first pass after a join ends, the model holds only this
        // device's own Workspace, which alone would read as the whole list.
        // A folder this device starts in holds no others.
        let loading = workspaces.isEmpty || model.lastSynced == nil && !model.starting
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                BackButton { model.leaveArrival() }
                Spacer()
            }
            .padding(.horizontal, 8)
            .frame(minHeight: RowMetrics.target)
            FirstRunStyle.title("Your Workspaces", size: 40)
            FirstRunStyle.stepLead("Each device keeps its tabs in a Workspace named after the device.")
                .padding(.bottom, 12)
            List {
                Section {
                    if loading {
                        HStack(spacing: Space.rowGap) {
                            ProgressView().tint(FirstRunStyle.cyan).frame(width: Tile.heading)
                            FirstRunStyle.lead("Loading your Workspaces…")
                        }
                        .frame(minHeight: RowMetrics.chooser)
                    } else {
                        ForEach(workspaces, id: \.id) { workspace in
                            row(workspace)
                        }
                    }
                }
                .listRowBackground(FirstRunStyle.field)
            }
            .scrollContentBackground(.hidden)
            .scrollEdgeFade()
            Spacer()
            if model.offeringDirect {
                VStack(alignment: .leading, spacing: Space.lines) {
                    Toggle(isOn: $syncsDirectly) {
                        Label {
                            Text("Crosslink Sync")
                                .font(.system(.body, weight: .medium))
                        } icon: {
                            Image("crosslink").resizable().frame(width: Glyph.slot, height: Glyph.slot)
                        }
                    }
                    .tint(FirstRunStyle.cyan)
                    Text("When your devices are on the same network, Sval syncs changes between the devices directly, within a few seconds.")
                        .font(.system(.footnote))
                        .foregroundStyle(FirstRunStyle.muted)
                }
                .padding(14)
                .background(FirstRunStyle.field, in: .rect(cornerRadius: 12))
                .padding(.bottom, 12)
            }
            // Sval starts on this device's own Workspace, made once the
            // folder is read (14l).
            FirstRunStyle.primary("Start Browsing") {
                if model.offeringDirect {
                    UserDefaults.standard.set(syncsDirectly, forKey: AppModel.directKey)
                    model.offeringDirect = false
                    model.updateDirect()
                }
                if let own = model.ownWorkspace { model.browser.showWorkspace(own.id) }
                model.welcoming = false
            }
            .disabled(model.ownWorkspace == nil)
        }
        .padding(.horizontal, FirstRunStyle.side)
        .padding(.bottom, FirstRunStyle.side)
        .accessibilityAction(.escape) { model.leaveArrival() }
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
/// browser, in Settings › Apps › Sval › Default Browser App, so Set as
/// Default takes them to Sval's page there.
private struct DefaultBrowserStep: View {
    @Environment(AppModel.self) private var model
    @Environment(\.openURL) private var openURL

    var body: some View {
        FirstRunHero(
            skip: "Not Now",
            onSkip: { model.offeringDefaultBrowser = false },
            onBack: { model.backFromDefaultBrowser() }
        ) {
            FirstRunStyle.headline("Make Sval your default browser?", size: 40)
        } foot: {
            FirstRunStyle.primary("Set as Default") {
                model.offeringDefaultBrowser = false
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
        }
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
                    FirstRunStyle.lead(detail, font: .system(.subheadline))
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

    func makeUIView(context: Context) -> FocusingTextField {
        let field = FocusingTextField()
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

    func updateUIView(_ field: FocusingTextField, context: Context) {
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
