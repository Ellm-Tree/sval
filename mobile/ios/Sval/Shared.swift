// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation

/// The shared folder a pass reads and writes, wherever it is: a folder the
/// user picked in Files, a folder on an SMB share, or a folder in the user's
/// Dropbox or OneDrive (mobile spec §8.1).
/// Paths are relative to it, as the engine names them (`sval/ws/...`).
protocol SharedFolder: Sendable {
    /// The folder for one pass, or another run of calls, to use and then let
    /// go. Off the main actor: a cloud folder asks its provider what changed
    /// here, once for the whole run. Outside one, each call asks.
    func beginPass() -> SharedFolder
    /// The entries directly in `directory`. A directory that does not exist
    /// holds none.
    func list(_ directory: String) throws -> [String]
    /// The files directly in `directory`, with their sizes and times, for a
    /// caller that decides what to read before reading it.
    func files(_ directory: String) throws -> [FileEntry]
    /// Whether `path` exists. A folder it can't reach throws, so that is
    /// never taken for a folder without Sval's data.
    func exists(_ path: String) throws -> Bool
    func read(_ path: String) throws -> Data
    /// Writes so that no reader sees half of it.
    func write(_ path: String, _ data: Data) throws
    func delete(_ path: String) throws
    /// Renames the file at `from` to `to`, and refuses when anything is at
    /// `to`, so nothing is ever replaced.
    func move(_ from: String, to: String) throws
}

extension SharedFolder {
    func beginPass() -> SharedFolder { self }
}

extension Folder: SharedFolder {}

/// Where the shared folder is.
enum Source: Equatable {
    case files(URL)
    case smb(SmbLocation)
    /// A folder in the user's Dropbox, by its Dropbox path (`/Sval`).
    case dropbox(String)
    /// A folder with another cloud provider, by its path there (`Sval`).
    case cloud(CloudService, String)
    /// A folder on a WebDAV server, a Nextcloud's included.
    case webDav(WebDavLocation)
}

/// A folder on an SMB share, through the Rust connector. Each call blocks on
/// the network, so none is made on the main actor.
struct SmbShared: SharedFolder {
    let folder: SmbFolder

    func list(_ directory: String) throws -> [String] {
        try folder.list(directory: directory)
    }

    func files(_ directory: String) throws -> [FileEntry] {
        try folder.files(directory: directory)
    }

    func exists(_ path: String) throws -> Bool {
        try folder.exists(path: path)
    }

    func read(_ path: String) throws -> Data {
        try folder.read(path: path)
    }

    func write(_ path: String, _ data: Data) throws {
        try folder.write(path: path, bytes: data)
    }

    func delete(_ path: String) throws {
        try folder.delete(path: path)
    }

    func move(_ from: String, to: String) throws {
        try folder.moveFile(from: from, to: to)
    }
}

/// Where an SMB folder is, kept between launches. The password is kept in the
/// Keychain, apart from the rest.
enum SmbSettings {
    private static let key = "smbLocation"

    static func save(_ location: SmbLocation) throws {
        let fields = [
            "host": location.host, "share": location.share,
            "path": location.path, "username": location.username,
        ]
        UserDefaults.standard.set(fields, forKey: key)
        try Secrets.keychain.storeSmbPassword(Data(location.password.utf8))
    }

    static func load() -> SmbLocation? {
        guard let fields = UserDefaults.standard.dictionary(forKey: key) as? [String: String],
              let host = fields["host"], let share = fields["share"],
              let password = Secrets.keychain.smbPassword()
        else { return nil }
        return SmbLocation(
            host: host, share: share, path: fields["path"] ?? "",
            username: fields["username"] ?? "",
            password: String(decoding: password, as: UTF8.self))
    }

    static func forget() {
        UserDefaults.standard.removeObject(forKey: key)
        Secrets.keychain.forgetSmbPassword()
    }
}

/// One watch on a shared folder, through a Rust connector's watcher.
protocol ChangeWait: AnyObject, Sendable {
    /// Blocks until something in the folder changes, and returns the paths
    /// that changed, or none when the folder didn't say which. Nil once the
    /// watch is cancelled.
    func next() throws -> [String]?
    /// Ends the wait under way, as soon as the connector can, and every
    /// wait after it.
    func cancel()
}

extension SmbWatcher: ChangeWait {
    func next() throws -> [String]? {
        switch try wait() {
        case .changed(let paths): paths
        case .cancelled: nil
        }
    }
}

/// Reports changes to an SMB or cloud folder while the app is open, from a
/// thread of its own: the server holds a request until something below the
/// folder changes.
final class ChangeWatcher: @unchecked Sendable {
    private let name: String
    private let retry: TimeInterval
    private let open: @Sendable () throws -> ChangeWait?
    private let onChange: @MainActor ([String]) -> Void
    /// Guards `stopped` and `current`, and wakes the wait between watches.
    private let condition = NSCondition()
    private var stopped = false
    private var current: ChangeWait?

    /// `open` makes a watch, or nil when there is nothing to watch with.
    /// `retry` is how long to wait before watching again after a watch ends
    /// in an error, such as the phone leaving the network. `onChange` gets
    /// the paths that changed, or none when the folder didn't say which.
    init(
        name: String, retry: TimeInterval = 30,
        open: @escaping @Sendable () throws -> ChangeWait?,
        onChange: @escaping @MainActor ([String]) -> Void
    ) {
        self.name = name
        self.retry = retry
        self.open = open
        self.onChange = onChange
    }

    func start() {
        let thread = Thread { [self] in run() }
        thread.name = "\(name) watch"
        thread.start()
    }

    /// Cancels the watch, which ends its wait and closes its connection, and
    /// ends the wait between watches. A Dropbox long poll under way still
    /// runs out before its thread ends.
    func stop() {
        let watch = condition.withLock {
            stopped = true
            condition.broadcast()
            defer { current = nil }
            return current
        }
        watch?.cancel()
    }

    private var isStopped: Bool {
        condition.withLock { stopped }
    }

    /// Watches until `stop`. `start` runs it on a thread of its own.
    func run() {
        while true {
            do {
                guard let watch = try open() else { return }
                let adopted = condition.withLock {
                    if !stopped { current = watch }
                    return !stopped
                }
                guard adopted else {
                    watch.cancel()
                    return
                }
                Diagnostics.log("watch: \(name) watch started")
                while let paths = try watch.next(), !isStopped {
                    let onChange = onChange
                    Task { @MainActor in onChange(paths) }
                }
                Diagnostics.log("watch: \(name) watch stopped")
                return
            } catch {
                // A stop can end a wait with an error, which is no failure.
                guard !isStopped else { return }
                Diagnostics.log("watch: \(name) watch ended: \(Diagnostics.name(error))")
                guard !rest() else { return }
            }
        }
    }

    /// Waits `retry` seconds, or until `stop`, and says whether it stopped.
    private func rest() -> Bool {
        condition.withLock {
            let until = Date(timeIntervalSinceNow: retry)
            while !stopped, condition.wait(until: until) {}
            return stopped
        }
    }
}

/// Sval's app on Dropbox. The key is public: the app signs in with PKCE and
/// holds no secret.
enum DropboxApp {
    static let key = "94ncbej3k9vjzo7"
    /// Dropbox sends a phone app back through `db-<app key>`, as its own
    /// SDK does: a redirect it accepts without listing it on the app, which
    /// otherwise takes only HTTPS. The sign-in sheet catches it, so no other
    /// app is asked to open it.
    static let scheme = "db-\(key)"
    static let redirect = "db-\(key)://2/token"
}

/// A folder in the user's Dropbox, through the Rust connector. Each call
/// blocks on the network, so none is made on the main actor.
struct DropboxShared: SharedFolder {
    let folder: DropboxFolder

    func list(_ directory: String) throws -> [String] {
        try folder.list(directory: directory)
    }

    func files(_ directory: String) throws -> [FileEntry] {
        try folder.files(directory: directory)
    }

    func exists(_ path: String) throws -> Bool {
        try folder.exists(path: path)
    }

    func read(_ path: String) throws -> Data {
        try folder.read(path: path)
    }

    func write(_ path: String, _ data: Data) throws {
        try folder.write(path: path, bytes: data)
    }

    func delete(_ path: String) throws {
        try folder.delete(path: path)
    }

    func move(_ from: String, to: String) throws {
        try folder.moveFile(from: from, to: to)
    }
}

/// Which Dropbox folder is the shared folder, kept between launches. The
/// sign-in is kept in the Keychain, apart from it.
enum DropboxSettings {
    private static let key = "dropboxFolder"

    static func save(root: String, token: String) throws {
        try Secrets.keychain.storeDropboxToken(token)
        UserDefaults.standard.set(root, forKey: key)
    }

    static func load() -> String? {
        guard Secrets.keychain.dropboxToken() != nil else { return nil }
        return UserDefaults.standard.string(forKey: key)
    }

    static func forget() {
        UserDefaults.standard.removeObject(forKey: key)
        Secrets.keychain.forgetDropboxToken()
        // What was kept of the folder's files goes with it.
        dropboxForgetReads()
    }
}

extension DropboxWatcher: ChangeWait {
    func next() throws -> [String]? {
        while true {
            switch try wait() {
            case .changed(let names): return names
            case .unchanged: continue
            case .cancelled: return nil
            }
        }
    }
}

/// A row is identified by its node id, so a sheet can present one.
extension OutlineRow: Identifiable {}

/// How Sval signs in to OneDrive.
enum OneDriveApp {
    /// Microsoft's form of an iPhone app's redirect, from the app's bundle
    /// identifier. The sign-in sheet catches it, so no other app is asked to
    /// open it.
    static let scheme = "msauth.app.sval.ios"
    static let redirect = "\(scheme)://auth"
}

/// How Sval signs in to Google Drive.
enum GoogleDriveApp {
    /// Google's form of an iPhone app's redirect, from the app's client id
    /// (`google_drive::IOS` in `tools/sval-cloud`). The sign-in sheet catches
    /// it, so no other app is asked to open it.
    static let scheme = "com.googleusercontent.apps.929884126485-dhinebsbuk0ed5r4vt7r155cng17l7d1"
    static let redirect = "\(scheme):/signed-in"
}

extension CloudService {
    /// What the provider goes by.
    var name: String {
        switch self {
        case .oneDrive: "OneDrive"
        case .googleDrive: "Google Drive"
        case .nextcloud: "Nextcloud"
        case .webDav: "WebDAV"
        }
    }

    /// The provider in what the app keeps.
    var key: String {
        switch self {
        case .oneDrive: "onedrive"
        case .googleDrive: "googledrive"
        case .nextcloud: "nextcloud"
        case .webDav: "webdav"
        }
    }

    init?(key: String) {
        guard let service = [Self.oneDrive, .googleDrive, .nextcloud, .webDav].first(where: { $0.key == key }) else { return nil }
        self = service
    }
}

extension WebDavLocation {
    /// The folders from the top of what the user sees to this one. Where a
    /// Nextcloud keeps a user's files (`remote.php/dav/files/<id>`) is left
    /// out.
    var folders: [String] {
        let parts = path.split(separator: "/").map(String.init)
        guard service == .nextcloud, let files = parts.firstIndex(of: "remote.php") else { return parts }
        return Array(parts.dropFirst(files + 4))
    }

    /// What the top goes by.
    var topNames: [String] { [service == .nextcloud ? service.name : host] }
}

/// Where a folder on a WebDAV server is, kept between launches. The password
/// is kept in the Keychain, apart from the rest.
enum WebDavSettings {
    private static let key = "webDavLocation"

    static func save(_ location: WebDavLocation) throws {
        try Secrets.keychain.storeWebDavPassword(Data(location.password.utf8))
        let fields = [
            "service": location.service.key, "host": location.host,
            "path": location.path, "username": location.username,
        ]
        UserDefaults.standard.set(fields, forKey: key)
    }

    static func load() -> WebDavLocation? {
        guard let fields = UserDefaults.standard.dictionary(forKey: key) as? [String: String],
              let service = fields["service"].flatMap(CloudService.init(key:)),
              let host = fields["host"], let path = fields["path"],
              let password = Secrets.keychain.webDavPassword()
        else { return nil }
        return WebDavLocation(
            service: service, host: host, path: path, username: fields["username"] ?? "",
            password: String(decoding: password, as: UTF8.self))
    }

    static func forget() {
        UserDefaults.standard.removeObject(forKey: key)
        Secrets.keychain.forgetWebDavPassword()
    }
}

/// A folder with a cloud provider, through the Rust connector the desktop
/// shares. Each call blocks on the network, so none is made on the main
/// actor.
struct CloudShared: SharedFolder {
    let folder: CloudFolder

    func beginPass() -> SharedFolder {
        CloudShared(folder: folder.beginPass())
    }

    func list(_ directory: String) throws -> [String] {
        try folder.list(directory: directory)
    }

    func files(_ directory: String) throws -> [FileEntry] {
        try folder.files(directory: directory)
    }

    func exists(_ path: String) throws -> Bool {
        try folder.exists(path: path)
    }

    func read(_ path: String) throws -> Data {
        try folder.read(path: path)
    }

    func write(_ path: String, _ data: Data) throws {
        try folder.write(path: path, bytes: data)
    }

    func delete(_ path: String) throws {
        try folder.delete(path: path)
    }

    func move(_ from: String, to: String) throws {
        try folder.moveFile(from: from, to: to)
    }
}

/// Which folder with a cloud provider is the shared folder, kept between
/// launches. The sign-in is kept in the Keychain, apart from it.
enum CloudSettings {
    private static let key = "cloudFolder"
    private static let savedKey = "cloudSignInSaved"
    /// How old a kept sign-in is before a renewed one replaces it.
    /// Microsoft's last 90 days and stay good once renewed.
    private static let renewAfter: TimeInterval = 7 * 24 * 60 * 60

    static func save(_ service: CloudService, root: String, token: String) throws {
        try Secrets.keychain.storeCloudToken(token, for: service)
        UserDefaults.standard.set(["service": service.key, "root": root], forKey: key)
        UserDefaults.standard.set(Date.now, forKey: savedKey)
    }

    static func load() -> (service: CloudService, root: String)? {
        guard let fields = UserDefaults.standard.dictionary(forKey: key) as? [String: String],
              let service = fields["service"].flatMap(CloudService.init(key:)), let root = fields["root"],
              Secrets.keychain.cloudToken(for: service) != nil
        else { return nil }
        return (service, root)
    }

    /// Whether a renewed sign-in should replace the one kept at `saved`. A
    /// clock set back since makes it due.
    static func isDue(saved: Date?, now: Date = .now) -> Bool {
        guard let saved else { return true }
        return !(0..<renewAfter).contains(now.timeIntervalSince(saved))
    }

    /// Keeps the sign-in the provider gave in place of the last, once the
    /// one kept is old enough. The one kept stays good, so a Keychain that
    /// refuses costs nothing until the next.
    static func renew(_ service: CloudService, token: String) {
        guard isDue(saved: UserDefaults.standard.object(forKey: savedKey) as? Date) else { return }
        do {
            try Secrets.keychain.storeCloudToken(token, for: service)
            UserDefaults.standard.set(Date.now, forKey: savedKey)
        } catch {
            Diagnostics.log("cloud: the renewed sign-in was not kept: \(Diagnostics.name(error))")
        }
    }

    static func forget() {
        UserDefaults.standard.removeObject(forKey: key)
        UserDefaults.standard.removeObject(forKey: savedKey)
        Secrets.keychain.forgetCloudToken(for: .oneDrive)
        Secrets.keychain.forgetCloudToken(for: .googleDrive)
    }
}

extension CloudWatcher: ChangeWait {
    func next() throws -> [String]? {
        // The provider says that something changed, not what.
        try wait() ? [] : nil
    }
}

/// A provider Sval signs in to from first run, then lists the folders of.
enum CloudAccount {
    case dropbox, oneDrive, googleDrive

    /// What the sign-in page is about to ask for.
    var access: String {
        switch self {
        case .dropbox, .oneDrive:
            "\(name) asks for access to all your files, but Sval only uses the folder you pick next."
        case .googleDrive:
            "Sval can only see the folders it makes in your Google Drive."
        }
    }

    var name: String {
        switch self {
        case .dropbox: "Dropbox"
        case .oneDrive: CloudService.oneDrive.name
        case .googleDrive: CloudService.googleDrive.name
        }
    }

    var scheme: String {
        switch self {
        case .dropbox: DropboxApp.scheme
        case .oneDrive: OneDriveApp.scheme
        case .googleDrive: GoogleDriveApp.scheme
        }
    }

    /// The page to open, the verifier that finishes the sign-in, and the
    /// state the address the user comes back to must carry, if any.
    func begin() throws -> (url: String, verifier: String, state: String?) {
        switch self {
        case .dropbox:
            let begun = dropboxSignIn(appKey: DropboxApp.key, redirect: DropboxApp.redirect)
            return (begun.url, begun.verifier, nil)
        case .oneDrive:
            let begun = try cloudSignIn(service: .oneDrive, redirect: OneDriveApp.redirect)
            return (begun.url, begun.verifier, begun.state)
        case .googleDrive:
            let begun = try cloudSignIn(service: .googleDrive, redirect: GoogleDriveApp.redirect)
            return (begun.url, begun.verifier, begun.state)
        }
    }

    /// Trades `code` for a sign-in that lasts. It blocks on the network.
    func finish(verifier: String, code: String) throws -> String {
        switch self {
        case .dropbox:
            try dropboxFinishSignIn(appKey: DropboxApp.key, verifier: verifier, code: code, redirect: DropboxApp.redirect)
        case .oneDrive:
            try cloudFinishSignIn(service: .oneDrive, verifier: verifier, code: code, redirect: OneDriveApp.redirect)
        case .googleDrive:
            try cloudFinishSignIn(service: .googleDrive, verifier: verifier, code: code, redirect: GoogleDriveApp.redirect)
        }
    }

    /// Lists the folders of the user's files. It blocks on the network.
    func browser(token: String) throws -> any FolderBrowser {
        switch self {
        case .dropbox: try DropboxFolder.connect(appKey: DropboxApp.key, refreshToken: token, root: "")
        case .oneDrive: try CloudFolder.connect(service: .oneDrive, refreshToken: token, root: "")
        case .googleDrive: try CloudFolder.connect(service: .googleDrive, refreshToken: token, root: "")
        }
    }
}

/// The folders of a user's files with a provider or of a server's share, for
/// choosing one.
protocol FolderBrowser: AnyObject, Sendable {
    func folders(directory: String) throws -> [String]
    func makeFolder(path: String) throws
}

extension DropboxFolder: FolderBrowser {}
extension CloudFolder: FolderBrowser {}
extension SmbFolder: FolderBrowser {}
