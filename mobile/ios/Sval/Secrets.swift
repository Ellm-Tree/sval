// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation
import Security

/// Where the keys and ids are kept, by account.
protocol KeyStore: Sendable {
    /// The item, nil when there is none, and an error for any other
    /// failure.
    func find(account: String) throws -> Data?
    func store(_ data: Data, account: String) throws
    func delete(account: String)
}

/// The keys and ids this device keeps, by what each is for.
struct Secrets: Sendable {
    let store: KeyStore
    /// Where the user's devices share the sync key, nil for a phone that
    /// keeps to its own store.
    var shared: KeyStore? = nil

    /// This device's own, in its Keychain, with the sync key shared through
    /// iCloud Keychain.
    static let keychain = Secrets(store: Keychain(), shared: ICloudKeychain())

    /// The 16 bytes this device writes its file under. The item is this
    /// device's alone, so it outlasts the app's own copy and never reaches
    /// another device (`docs/host-contract.md` §5).
    func deviceId() throws -> Data {
        try existingOrNew(account: "device-id", count: 16)
    }

    /// The key this device's own copy of the document is sealed under.
    func localKey() throws -> Data {
        try existingOrNew(account: "local-key", count: 32)
    }

    func syncKey() -> Data? {
        read(account: "sync-key")
    }

    /// Keeps `key` on this device, and shares it with the user's other
    /// devices where iCloud Keychain can be reached. A refusal there never
    /// fails the call: this device's own copy is the one it syncs with.
    func storeSyncKey(_ key: Data) throws {
        try store.store(key, account: "sync-key")
        do {
            try shared?.store(key, account: ICloudKeychain.account)
        } catch {
            Diagnostics.log("icloud keychain: did not store the key, \(Diagnostics.name(error))")
        }
    }

    /// The sync key another of the user's devices shared, nil when there is
    /// none or iCloud Keychain can't be reached.
    func sharedSyncKey() -> Data? {
        guard let key = try? shared?.find(account: ICloudKeychain.account), key.count == 32 else { return nil }
        return key
    }

    /// Keeps a key `sharedSyncKey` gave. It is never written back, which
    /// could undo a new key another device shared in between.
    func keepSharedSyncKey(_ key: Data) throws {
        try store.store(key, account: "sync-key")
    }

    func forgetSyncKey() {
        store.delete(account: "sync-key")
    }

    /// The password for the SMB share the shared folder is on.
    func smbPassword() -> Data? {
        read(account: "smb-password")
    }

    func storeSmbPassword(_ password: Data) throws {
        try store.store(password, account: "smb-password")
    }

    func forgetSmbPassword() {
        store.delete(account: "smb-password")
    }

    /// The password for the WebDAV server the shared folder is on.
    func webDavPassword() -> Data? {
        read(account: "webdav-password")
    }

    func storeWebDavPassword(_ password: Data) throws {
        try store.store(password, account: "webdav-password")
    }

    func forgetWebDavPassword() {
        store.delete(account: "webdav-password")
    }

    /// Dropbox's refresh token, from signing in to the Dropbox the shared
    /// folder is in.
    func dropboxToken() -> String? {
        read(account: "dropbox-token").map { String(decoding: $0, as: UTF8.self) }
    }

    func storeDropboxToken(_ token: String) throws {
        try store.store(Data(token.utf8), account: "dropbox-token")
    }

    func forgetDropboxToken() {
        store.delete(account: "dropbox-token")
    }

    /// The refresh token for `service`, from signing in to the account the
    /// shared folder is in.
    func cloudToken(for service: CloudService) -> String? {
        read(account: "\(service.key)-token").map { String(decoding: $0, as: UTF8.self) }
    }

    func storeCloudToken(_ token: String, for service: CloudService) throws {
        try store.store(Data(token.utf8), account: "\(service.key)-token")
    }

    func forgetCloudToken(for service: CloudService) {
        store.delete(account: "\(service.key)-token")
    }

    /// Kagi's Privacy Pass tokens and their state (`KagiPrivacyPass`).
    func kagiPrivacyPass() -> Data? {
        read(account: "kagi-privacy-pass")
    }

    func storeKagiPrivacyPass(_ stock: Data) throws {
        try store.store(stock, account: "kagi-privacy-pass")
    }

    func forgetKagiPrivacyPass() {
        store.delete(account: "kagi-privacy-pass")
    }

    /// The sign-in this device keeps for Satellite Feed `feed`, for the
    /// server `origin` alone: a token or password entered for one server
    /// never goes to another, however the feed's source changes (feeds spec
    /// §1.2). Each device signs in for itself, so it never syncs.
    func feedSecret(_ feed: String, origin: String) -> String? {
        guard let data = read(account: "feed-token:\(feed)"),
              let kept = try? JSONDecoder().decode(FeedSecret.self, from: data),
              kept.origin == origin else { return nil }
        return kept.secret
    }

    func storeFeedSecret(_ secret: String, feed: String, origin: String) throws {
        try store.store(JSONEncoder().encode(FeedSecret(origin: origin, secret: secret)), account: "feed-token:\(feed)")
    }

    func forgetFeedSecret(_ feed: String) {
        store.delete(account: "feed-token:\(feed)")
    }

    private struct FeedSecret: Codable {
        let origin: String
        let secret: String
    }

    /// The item, or a new random one when the Keychain has none. Only a
    /// missing item makes a new one: a read that fails for another reason
    /// throws, since a new device id over a live own copy, or a new local
    /// key, which seals that copy, would cost what the copy holds.
    private func existingOrNew(account: String, count: Int) throws -> Data {
        if let data = try store.find(account: account) {
            return data
        }
        var bytes = Data(count: count)
        let status = bytes.withUnsafeMutableBytes {
            SecRandomCopyBytes(kSecRandomDefault, count, $0.baseAddress!)
        }
        guard status == errSecSuccess else {
            throw SecretsError.status(status)
        }
        try store.store(bytes, account: account)
        return bytes
    }

    private func read(account: String) -> Data? {
        (try? store.find(account: account)) ?? nil
    }
}

/// The Keychain's items under the app's service, readable after first
/// unlock. These copies never leave the device: they are in neither iCloud
/// Keychain nor a backup (key-storage spec, "Keys on mobile").
struct Keychain: KeyStore {
    private static let service = "app.sval.ios"

    private func query(account: String) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: Self.service,
            kSecAttrAccount as String: account,
        ]
    }

    func find(account: String) throws -> Data? {
        var request = query(account: account)
        request[kSecReturnData as String] = true
        var result: AnyObject?
        let status = SecItemCopyMatching(request as CFDictionary, &result)
        if status == errSecItemNotFound { return nil }
        guard status == errSecSuccess, let data = result as? Data else {
            throw SecretsError.status(status)
        }
        return data
    }

    func store(_ data: Data, account: String) throws {
        SecItemDelete(query(account: account) as CFDictionary)
        var item = query(account: account)
        item[kSecValueData as String] = data
        item[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        let status = SecItemAdd(item as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw SecretsError.status(status)
        }
    }

    func delete(account: String) {
        SecItemDelete(query(account: account) as CFDictionary)
    }
}

/// The one item the user's devices share through iCloud Keychain: the sync
/// key, under the service, account and access group the Mac app uses
/// (`SvalICloudKeychain.sys.mjs`). An item under any other name is invisible
/// to the Mac.
struct ICloudKeychain: KeyStore {
    static let account = "sync key"
    private static let service = "sval"
    private static let group = "WN6TRJ4H8P.app.sval.shared"

    private func query(account: String) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: Self.service,
            kSecAttrAccount as String: account,
            kSecAttrAccessGroup as String: Self.group,
            kSecAttrSynchronizable as String: true,
        ]
    }

    func find(account: String) throws -> Data? {
        var request = query(account: account)
        request[kSecReturnData as String] = true
        var result: AnyObject?
        let status = SecItemCopyMatching(request as CFDictionary, &result)
        if status == errSecItemNotFound { return nil }
        guard status == errSecSuccess, let data = result as? Data else {
            throw SecretsError.status(status)
        }
        return data
    }

    /// Updates the item in place: a delete would reach every device before
    /// the new item does.
    func store(_ data: Data, account: String) throws {
        var item = query(account: account)
        item[kSecValueData as String] = data
        item[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
        var status = SecItemAdd(item as CFDictionary, nil)
        if status == errSecDuplicateItem {
            status = SecItemUpdate(query(account: account) as CFDictionary,
                                   [kSecValueData as String: data] as CFDictionary)
        }
        guard status == errSecSuccess else {
            throw SecretsError.status(status)
        }
    }

    /// Deletes the item from every device signed in to the Apple account.
    func delete(account: String) {
        SecItemDelete(query(account: account) as CFDictionary)
    }
}

/// The Keychain refused a request. Its status is the error's code, which
/// the log keeps (`Diagnostics.name`).
enum SecretsError: CustomNSError {
    case status(OSStatus)

    var errorCode: Int {
        switch self {
        case .status(let status): Int(status)
        }
    }
}
