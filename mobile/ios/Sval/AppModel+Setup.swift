// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import AVFoundation
import Foundation
import Security
import Observation
import UIKit

extension AppModel {
    /// Offers this phone's sync key to another device in the shared folder.
    func offerPairing() async throws -> Join.Offer {
        guard let key = secrets.syncKey() else { throw SyncError.notASvalFolder }
        let folder = try await sharedFolder()
        let offer = try await Task.detached { try Join.offer(key: key, in: folder) }.value
        Diagnostics.log("pair: offered")
        return offer
    }

    /// Whether the other device has taken `offer`: it deletes the file once
    /// it holds the key (`SvalPairing`'s `stillOffered`).
    func offerTaken(_ offer: Join.Offer) async -> Bool {
        guard let folder = try? await sharedFolder() else { return false }
        let still = try? await Task.detached { try folder.exists(offer.path) }.value
        return still == false
    }

    /// Takes back an offer nobody took.
    func withdraw(_ offer: Join.Offer) async {
        guard let folder = try? await sharedFolder() else { return }
        try? await Task.detached { try folder.delete(offer.path) }.value
        Diagnostics.log("pair: offer withdrawn")
    }

    /// Leaves the folder. The phone keeps browsing on its own copy, and
    /// keeps the sync key, so choosing the folder again syncs on with it.
    /// `startOver` also removes the key and everything the phone took from
    /// the folder, so a later join can't publish that into another folder.
    /// A pass still running goes on against the folder alone: once the
    /// syncer has left, nothing it holds reaches the own copy
    /// (`Syncer.leave`), and `sync` drops the pass's result.
    func leaveFolder(startOver: Bool) {
        UserDefaults.standard.removeObject(forKey: Self.bookmarkKey)
        SmbSettings.forget()
        DropboxSettings.forget()
        CloudSettings.forget()
        WebDavSettings.forget()
        source = nil
        stage = .chooseFolder
        starting = false
        guard startOver else { return }
        secrets.forgetSyncKey()
        // The old syncer removes its copy itself, so no change it is still
        // applying writes after. One still loading from launch is left by
        // the same route once it is ready.
        let old = syncer
        let loading = loadingSyncer
        syncer = nil
        loadingSyncer = nil
        // The load below is this one's alone: nothing loads beside it.
        syncerLoadFailed = false
        treeStore.reset()
        reindexLauncher()
        browser.refreshBar()
        // The folder's tabs and pins go with it, and so do their pages and
        // the pictures of them kept on disk.
        pinsByWorkspace = [:]
        browser.reconcile()
        PagePreviews.shared.keep(only: [])
        lastSynced = nil
        Task {
            do {
                var leaving = old
                if leaving == nil { leaving = try? await loading?.value }
                if let leaving { try await leaving.leave() } else { try Syncer.deleteLocalCopy(at: edges.ownCopy) }
                syncer = try await Task.detached { [ownCopy = edges.ownCopy, secrets] in
                    try Syncer.make(ownCopy: ownCopy, secrets: secrets)
                }.value
                // The phone browses on, in a fresh Workspace of its own.
                await refreshRows()
                if let own = ownWorkspace?.id { browser.showWorkspace(own) }
            } catch {
                Diagnostics.log("setup: the folder's data was not left: \(Diagnostics.name(error))")
                message = error.userMessage(or: Self.loadFailedText)
            }
        }
    }

    /// Back from the backup key: the phone leaves the folder it started in
    /// and drops the new sync key, so the folder's choice opens again. No
    /// pass runs before Continue, since `sync` waits for `.ready`, so the
    /// own copy holds only what the phone had, and it stays.
    func leaveStart() {
        secrets.forgetSyncKey()
        startedKey = nil
        leaveFolder(startOver: false)
    }

    /// Back from the Workspaces: the phone leaves the folder as Start Over
    /// does, so nothing a pass took from the folder stays, and setup opens
    /// again at its start.
    func leaveArrival() {
        welcoming = false
        offeringDirect = false
        leaveFolder(startOver: true)
        reopenSetup()
    }

    /// How often a join looks for the offer again (`CLAIM_POLL_MS` on the
    /// desktop): a code is usually typed before the provider has delivered
    /// the file.
    static let claimInterval: Duration = .seconds(5)

    /// Takes the sync key from a pairing code or a backup, then syncs. A
    /// pairing code keeps looking until the offer arrives or the user
    /// cancels.
    func join(code: String) async {
        joinTask?.cancel()
        let task = Task { await runJoin(code: code) }
        joinTask = task
        await task.value
    }

    func cancelJoin() {
        joinTask?.cancel()
        joinSleep?.cancel()
        waitingForOffer = false
        clearMessages()
    }

    private func runJoin(code: String) async {
        guard source != nil else { return }
        clearMessages()
        joinFailure = nil
        defer { waitingForOffer = false }
        do {
            if Codes.isPairingCode(code) {
                while true {
                    do {
                        try await claim(code: code)
                        break
                    } catch JoinError.noOffer {
                        Diagnostics.log("join: no offer yet")
                        waitingForOffer = true
                        message = "Waiting for the code to reach this device. Keep Sval open."
                        let sleep = Task { try await Task.sleep(for: Self.claimInterval) }
                        joinSleep = sleep
                        _ = try? await sleep.value
                        try Task.checkCancellation()
                    }
                }
            } else if let key = Codes.syncKey(fromBackup: code) {
                let folder = try await sharedFolder()
                guard try await Task.detached(operation: { try Join.matches(key: key, folder: folder) }).value else {
                    throw JoinError.backupForAnotherFolder
                }
                try secrets.storeSyncKey(key)
            } else {
                throw JoinError.notACode
            }
            clearMessages()
            keyUnconfirmed = false
            welcoming = true
            offeringDirect = true
            stage = .ready
            Diagnostics.log("join: key stored")
            await sync()
        } catch is CancellationError {
            Diagnostics.log("join: cancelled")
        } catch {
            Diagnostics.log("join: failed \(Diagnostics.name(error))")
            joinFailure = error as? JoinError
            message = error.userMessage(or: "Sval couldn't join that folder. Try again.")
        }
    }

    private func claim(code: String) async throws {
        let folder = try await sharedFolder()
        // Argon2id makes each try cost tens of milliseconds and 64 MiB, and an
        // SMB folder waits on the network, so it runs off the main actor.
        let claimed = try await Task.detached { try Join.claim(code: code, in: folder) }.value
        try secrets.storeSyncKey(claimed.key)
        // The offer goes only once the key is stored, so a join cut short
        // can be retried with the same code. On SMB and Dropbox the delete
        // waits on the network.
        let offer = claimed.offer
        try? await Task.detached { try folder.delete(offer) }.value
    }

    /// Opens the chosen folder, if there is one, and watches it for changes.
    /// A picked folder stays open to the app for as long as it is chosen.
    func open(previous: Source?) {
        stopWatching()
        // Each connection is made for the folder and key it began with.
        stopDirect()
        connected = nil
        if case .files(let url) = previous {
            url.stopAccessingSecurityScopedResource()
        }
        if case .files(let url) = source {
            _ = url.startAccessingSecurityScopedResource()
        }
        startWatching()
    }

    func stopWatching() {
        watcher?.stop()
        watcher = nil
        changeWatcher?.stop()
        changeWatcher = nil
    }

    /// Watches the folder for changes while the app is in the foreground.
    /// In the background, a held connection or a long poll would run for
    /// as long as iOS lets the app, playing audio included, for passes
    /// nobody sees; coming back runs a pass (`RootView`) and watches again.
    /// A cold launch into the foreground calls this from `init` and again on
    /// `willEnterForegroundNotification`, which UIKit posts as the launching
    /// scene comes to the foreground, so a watch already running is kept.
    func startWatching() {
        guard watcher == nil, changeWatcher == nil else { return }
        guard UIApplication.shared.applicationState != .background else { return }
        switch source {
        case .files(let url):
            let watcher = FolderWatcher(root: url) { [weak self] in self?.folderChanged($0) }
            watcher.start()
            self.watcher = watcher
        case .smb(let location):
            let watcher = ChangeWatcher(name: "SMB", open: { SmbWatcher(location: location) }) { [weak self] in
                self?.folderChanged($0)
            }
            watcher.start()
            changeWatcher = watcher
        case .dropbox(let root):
            let watcher = ChangeWatcher(
                name: "Dropbox",
                open: { [secrets] in
                    guard let token = secrets.dropboxToken() else { return nil }
                    return try DropboxWatcher.watch(appKey: DropboxApp.key, refreshToken: token, root: root)
                }
            ) { [weak self] in
                self?.folderChanged($0)
            }
            watcher.start()
            changeWatcher = watcher
        case .cloud(let service, let root):
            let watcher = ChangeWatcher(
                name: service.name,
                open: { [secrets] in
                    guard let token = secrets.cloudToken(for: service) else { return nil }
                    return try CloudWatcher.watch(service: service, refreshToken: token, root: root)
                }
            ) { [weak self] in
                self?.folderChanged($0)
            }
            watcher.start()
            changeWatcher = watcher
        case .webDav(let location):
            let watcher = ChangeWatcher(
                name: location.service.name, open: { try CloudWatcher.watchWebDav(location: location) }
            ) { [weak self] in
                self?.folderChanged($0)
            }
            watcher.start()
            changeWatcher = watcher
        case nil:
            break
        }
    }

    /// The shared folder, connecting to an SMB server or cloud provider first if
    /// need be.
    func sharedFolder() async throws -> SharedFolder {
        if case .files(let url) = source {
            return edges.files(url)
        }
        if let connected {
            return connected
        }
        switch source {
        case .smb(let location):
            let folder = try await Task.detached { try SmbShared(folder: SmbFolder.connect(location: location)) }.value
            connected = folder
            return folder
        case .dropbox(let root):
            guard let token = secrets.dropboxToken() else { throw ConnectorError.DropboxSignIn }
            let folder = try await Task.detached {
                try DropboxShared(folder: DropboxFolder.connect(appKey: DropboxApp.key, refreshToken: token, root: root))
            }.value
            connected = folder
            return folder
        case .cloud(let service, let root):
            guard let token = secrets.cloudToken(for: service) else {
                throw ConnectorError.CloudSignIn(service: service)
            }
            let folder = try await Task.detached {
                try CloudShared(folder: CloudFolder.connect(service: service, refreshToken: token, root: root))
            }.value
            connected = folder
            return folder
        case .webDav(let location):
            let folder = try await Task.detached {
                try CloudShared(folder: CloudFolder.connectWebDav(location: location))
            }.value
            connected = folder
            return folder
        case .files, nil:
            throw SyncError.notASvalFolder
        }
    }

    /// Keeps the sign-in a cloud provider gave in place of the last while
    /// the folder it is for is still the one in use.
    func keepRenewedSignIn() {
        guard case .cloud(let service, _) = source, let folder = (connected as? CloudShared)?.folder else { return }
        Task {
            // The connector answers once the call under way ends.
            guard let token = await Task.detached(operation: { folder.renewedSignIn() }).value,
                  (connected as? CloudShared)?.folder === folder else { return }
            CloudSettings.renew(service, token: token)
        }
    }

    /// Whether device `device` wrote the file at `path` in the folder: one
    /// of its own files in a document, the `.json` one, the `.loro` one a
    /// document on Loro keeps and the `.premigration` copy the move leaves
    /// (`device_path`, `loro_path`, `premigration_path`), or the temporary
    /// file an SMB write renames into place.
    nonisolated static func isOwnWrite(_ path: String, device: String?) -> Bool {
        let name = path.split(separator: "/").last.map(String.init) ?? path
        if name.hasPrefix("."), name.hasSuffix(".writing") { return true }
        guard let device else { return false }
        return [".json", ".loro", ".premigration"].contains { name == device + $0 }
    }

    /// The device id is the syncer's, read from the Keychain as it was
    /// made: only the syncer writes the own files.
    private func isOwn(_ path: String) -> Bool {
        Self.isOwnWrite(path, device: syncer?.deviceHex)
    }

    /// A change the watcher reported. One that names only this device's own
    /// writes brings nothing new. Any other starts a pass once the folder has
    /// been quiet for `settle`, or `settleLimit` after the first change, so a
    /// steady stream of changes never holds a pass off.
    func folderChanged(_ paths: [String]) {
        if !paths.isEmpty, paths.allSatisfy(isOwn) {
            return
        }
        passSoon(after: Self.settle) { [weak self] in
            guard let self else { return false }
            Diagnostics.log("watch: the folder changed")
            if waitingForOffer {
                joinSleep?.cancel()
                return false
            }
            return stage == .ready && UIApplication.shared.applicationState != .background
        }
    }

    /// Where the shared folder is, for Settings: a short path, the whole
    /// address, and the user name an SMB server is signed in with.
    var folderPlace: (short: String, full: String, user: String?)? {
        switch source {
        case .files(let picked):
            let url = Folder(shared: picked).root
            let parts = url.standardizedFileURL.pathComponents
            // iCloud Drive's folders live under this container on disk.
            if let cloud = parts.firstIndex(of: "com~apple~CloudDocs") {
                let inside = Array(parts[(cloud + 1)...])
                return ((["iCloud Drive"] + inside).joined(separator: " › "), url.path, nil)
            }
            return (url.lastPathComponent, url.path, nil)
        case .smb(let location):
            let folders = location.path.split(separator: "/").map(String.init)
            let short = ([location.host, location.share] + folders).joined(separator: " › ")
            let full = "smb://" + ([location.host, location.share] + folders).joined(separator: "/")
            return (short, full, location.username)
        case .dropbox(let root):
            let folders = root.split(separator: "/").map(String.init)
            return ((["Dropbox"] + folders).joined(separator: " › "), "Dropbox" + (root.isEmpty ? "" : root), nil)
        case .cloud(let service, let root):
            let folders = root.split(separator: "/").map(String.init)
            let parts = [service.name] + folders
            return (parts.joined(separator: " › "), parts.joined(separator: "/"), nil)
        case .webDav(let location):
            let short = location.topNames + location.folders
            let nextcloud = location.service == .nextcloud
            let full = (nextcloud ? "" : "https://") + ([location.host] + location.folders).joined(separator: "/")
            return (short.joined(separator: " › "), full, location.username)
        case nil:
            return nil
        }
    }

    func chooseFolder(_ url: URL) async {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        // A file provider's folder may still be downloading, so it is read
        // off the main actor, as `connectSmb` reads a server's.
        let secrets = secrets
        let files = edges.files
        let (found, bookmark) = await Task.detached {
            (Result { try Self.look(in: files(url), secrets: secrets) }, Result { try url.bookmarkData() })
        }.value
        let look: FolderLook
        do {
            look = try found.get()
            UserDefaults.standard.set(try bookmark.get(), forKey: Self.bookmarkKey)
        } catch {
            Diagnostics.log("files: the folder was not opened: \(Diagnostics.name(error))")
            message = error.userMessage(or: Self.openFailedText)
            return
        }
        source = .files(url)
        clearMessages()
        settle(look)
    }

    /// How often setup looks in a picked folder again while it offers to
    /// start syncing there.
    static let recheckInterval: Duration = .seconds(3)

    /// Looks in the picked folder again while setup offers to start
    /// syncing in it, and moves setup on once the folder holds Sval's
    /// data. A file provider lists a folder's items as it downloads them,
    /// so a folder another device syncs to can look empty when it is first
    /// picked. An SMB share or a Dropbox folder is read from its server,
    /// so its first look stands.
    func recheckPickedFolder() async {
        guard stage == .start, startedKey == nil, case .files(let url) = source else { return }
        let secrets = secrets
        let files = edges.files
        let look = await Task.detached {
            Self.askToDownload(url)
            return try? Self.look(in: files(url), secrets: secrets)
        }.value
        // Start Syncing or Back may have been chosen while the look ran.
        guard let look, look.holdsSval, stage == .start, startedKey == nil, source == .files(url) else { return }
        Diagnostics.log("files: Sval's data arrived in the picked folder")
        settle(look)
    }

    /// Asks iCloud to download the picked folder and Sval's directory in
    /// it. `startDownloadingUbiquitousItem(at:)` takes a directory as well
    /// as a file (`NSFileManager.h`).
    nonisolated private static func askToDownload(_ picked: URL) {
        let root = Folder(shared: picked).root
        for url in [root, root.appending(path: topDir, directoryHint: .isDirectory)] {
            guard (try? url.resourceValues(forKeys: [.isUbiquitousItemKey]))?.isUbiquitousItem == true else { continue }
            try? FileManager.default.startDownloadingUbiquitousItem(at: url)
        }
    }

    /// What the app says when a picked folder doesn't open, for an error
    /// with no sentence of its own.
    static let openFailedText = "Sval couldn't open that folder. Try again."

    /// As `openFailedText`, for a folder Sval was asked to make.
    static let makeFailedText = "Sval couldn't make the folder. Try a different name."

    /// Connects to a folder on an SMB share, and keeps it as the shared
    /// folder once it holds Sval's data.
    @discardableResult
    func connectSmb(_ picked: SmbLocation) async -> Error? {
        clearMessages()
        let secrets = secrets
        // A path to Sval's own directory names the folder that holds it
        // (spec §6.4), and that folder is what is kept and shown.
        var location = picked
        location.path = sharedRootOf(path: picked.path)
        do {
            let (folder, look) = try await Task.detached {
                let folder = try SmbShared(folder: SmbFolder.connect(location: location))
                return (folder, try Self.look(in: folder, secrets: secrets))
            }.value
            try SmbSettings.save(location)
            source = .smb(location)
            connected = folder
            settle(look)
            Diagnostics.log("smb: connected")
            return nil
        } catch {
            Diagnostics.log("smb: connect failed \(Diagnostics.name(error))")
            message = error.userMessage(or: Self.openFailedText)
            return error
        }
    }

    /// Keeps `root`, a folder in the Dropbox `token` signs in to, as the
    /// shared folder once it holds Sval's data.
    @discardableResult
    func connectDropbox(root picked: String, token: String) async -> Error? {
        clearMessages()
        let secrets = secrets
        // As `connectSmb` keeps its path.
        let root = sharedRootOf(path: picked)
        do {
            let (folder, look) = try await Task.detached {
                let folder = try DropboxShared(folder: DropboxFolder.connect(appKey: DropboxApp.key, refreshToken: token, root: root))
                return (folder, try Self.look(in: folder, secrets: secrets))
            }.value
            try DropboxSettings.save(root: root, token: token)
            source = .dropbox(root)
            connected = folder
            settle(look)
            Diagnostics.log("dropbox: connected")
            return nil
        } catch {
            Diagnostics.log("dropbox: connect failed \(Diagnostics.name(error))")
            return error
        }
    }

    /// Keeps `root`, a folder with `account` that `token` signs in to, as the
    /// shared folder once it holds Sval's data.
    func connect(_ account: CloudAccount, root: String, token: String) async -> Error? {
        switch account {
        case .dropbox: await connectDropbox(root: root, token: token)
        case .oneDrive: await connectCloud(.oneDrive, root: root, token: token)
        case .googleDrive: await connectCloud(.googleDrive, root: root, token: token)
        }
    }

    private func connectCloud(_ service: CloudService, root picked: String, token: String) async -> Error? {
        clearMessages()
        let secrets = secrets
        // As `connectSmb` keeps its path.
        let root = sharedRootOf(path: picked)
        do {
            let (folder, look) = try await Task.detached {
                let folder = try CloudShared(folder: CloudFolder.connect(service: service, refreshToken: token, root: root))
                return (folder, try Self.look(in: folder, secrets: secrets))
            }.value
            try CloudSettings.save(service, root: root, token: token)
            source = .cloud(service, root)
            connected = folder
            settle(look)
            Diagnostics.log("cloud: connected")
            return nil
        } catch {
            Diagnostics.log("cloud: connect failed \(Diagnostics.name(error))")
            return error
        }
    }

    /// Keeps a folder on a WebDAV server as the shared folder once it holds
    /// Sval's data.
    func connectWebDav(_ picked: WebDavLocation) async -> Error? {
        clearMessages()
        let secrets = secrets
        // As `connectSmb` keeps its path.
        var location = picked
        location.path = sharedRootOf(path: picked.path)
        do {
            let (folder, look) = try await Task.detached { [location] in
                let folder = try CloudShared(folder: CloudFolder.connectWebDav(location: location))
                return (folder, try Self.look(in: folder, secrets: secrets))
            }.value
            try WebDavSettings.save(location)
            source = .webDav(location)
            connected = folder
            settle(look)
            Diagnostics.log("webdav: connected")
            return nil
        } catch {
            Diagnostics.log("webdav: connect failed \(Diagnostics.name(error))")
            return error
        }
    }

    /// Whether `key`, the sync key this phone holds, if any, opens the Sval data
    /// in `folder`. A key kept from another folder, or one this folder has
    /// since replaced, opens nothing there: syncing with it writes files no
    /// other device reads and shows none of theirs. A folder that can't be
    /// read is taken as opened, so a failed read never costs the key.
    nonisolated static func keyOpens(_ folder: SharedFolder, key: Data?) -> Bool {
        guard let key else { return true }
        return (try? Join.matches(key: key, folder: folder)) ?? true
    }

    /// What a chosen folder holds for this phone.
    struct FolderLook: Sendable {
        let holdsSval: Bool
        /// Whether the sync key this phone holds opens it (`keyOpens`).
        let opens: Bool
        /// The key from iCloud Keychain, when this phone has none that
        /// opens the folder and that one does.
        let sharedKey: Data?
    }

    nonisolated static func look(in folder: SharedFolder, secrets: Secrets) throws -> FolderLook {
        let held = secrets.syncKey()
        let opens = keyOpens(folder, key: held)
        var shared: Data?
        if held == nil || !opens, let key = secrets.sharedSyncKey(),
           (try? Join.matches(key: key, folder: folder)) == true {
            shared = key
        }
        return FolderLook(holdsSval: try folder.exists(topDir), opens: opens, sharedKey: shared)
    }

    /// Moves setup on once a folder is chosen. A key from iCloud Keychain
    /// that opens the folder joins it with no code. One this phone can't
    /// keep leaves the code to type.
    private func settle(_ look: FolderLook) {
        if let key = look.sharedKey {
            do {
                try secrets.keepSharedSyncKey(key)
                keyUnconfirmed = false
                welcoming = true
                offeringDirect = true
                stage = .ready
                Diagnostics.log("join: the key from iCloud Keychain used")
                passSoon()
                return
            } catch {
                Diagnostics.log("join: the key from iCloud Keychain was not kept, \(Diagnostics.name(error))")
            }
        }
        noteKey(opens: look.opens)
        stage = stage(holdsSval: look.holdsSval)
        if stage == .ready { passSoon() }
    }

    private func noteKey(opens: Bool) {
        guard secrets.syncKey() != nil else { return }
        keyUnconfirmed = !opens
        if !opens { Diagnostics.log("join: the kept sync key opens nothing in this folder") }
    }

    func stage(holdsSval: Bool) -> Stage {
        Self.stage(hasKey: secrets.syncKey() != nil, keyUnconfirmed: keyUnconfirmed, holdsSval: holdsSval)
    }

    /// Where setup goes once a folder is chosen: a folder with Sval's data
    /// is joined, and an empty one can be started, with a kept key too, as
    /// the desktop moves sync to another folder. The user confirms a start,
    /// since a cloud folder still downloading can look empty. A kept key the
    /// folder didn't confirm joins it.
    nonisolated static func stage(hasKey: Bool, keyUnconfirmed: Bool, holdsSval: Bool) -> Stage {
        guard holdsSval else { return .start }
        if hasKey { return keyUnconfirmed ? .join : .ready }
        return .join
    }

    /// Starts syncing in the chosen folder, which holds no Sval data: this
    /// phone makes the sync key, and its first pass writes the folder's.
    /// A phone that kept its sync key starts with that key: its backup
    /// still holds, and setup goes straight to the browser.
    func startSync() {
        if secrets.syncKey() != nil {
            keyUnconfirmed = false
            starting = true
            stage = .ready
            Diagnostics.log("start: the kept sync key used")
            passSoon()
            return
        }
        var key = Data(count: 32)
        let made = key.withUnsafeMutableBytes { SecRandomCopyBytes(kSecRandomDefault, 32, $0.baseAddress!) }
        guard made == errSecSuccess else {
            message = "This device couldn't make a sync key. Try again."
            return
        }
        do {
            try secrets.storeSyncKey(key)
        } catch {
            Diagnostics.log("start: the sync key was not kept: \(Diagnostics.name(error))")
            message = error.userMessage(or: "This device couldn't save the sync key. Try again.")
            return
        }
        startedKey = key
        keyUnconfirmed = false
        starting = true
        Diagnostics.log("start: a sync key made")
    }

    /// Leaves the backup key behind and opens the browser on the new sync.
    func finishStart() async {
        startedKey = nil
        welcoming = true
        stage = .ready
        await sync()
    }

    static func resolveBookmark() -> URL? {
        guard let data = UserDefaults.standard.data(forKey: bookmarkKey) else { return nil }
        var stale = false
        guard let url = try? URL(resolvingBookmarkData: data, bookmarkDataIsStale: &stale) else {
            return nil
        }
        if stale, let fresh = try? url.bookmarkData() {
            UserDefaults.standard.set(fresh, forKey: bookmarkKey)
        }
        return url
    }
}
