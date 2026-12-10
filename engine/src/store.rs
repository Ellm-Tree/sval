// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! `StorageProvider`, the seam through which all platform I/O passes.
//!
//! A workspace document is never written to storage in the clear, and never
//! under its own name: [`save_document`] seals it with [`crate::crypto::seal`]
//! and hashes the workspace id with [`crate::crypto::hashed_name`] before
//! either touches a [`StorageProvider`]. What lands on a user's iCloud,
//! OneDrive or plain folder is ciphertext at an unreadable path.
//!
//! Layout is one file per device per document, `sval/ws/<hashed>/<device>.json`.
//! Two devices never write the same file. A cloud sync client resolves a
//! same-file race by keeping both writes as a "conflicted copy", so this
//! layout leaves it no race to resolve for workspace data.

use crate::crypto::{self, Key};
use crate::types::{Document, Error};
use std::collections::BTreeMap;
use std::sync::Mutex;

/// Everything sval-core needs from a storage backend.
///
/// This is the seam a WASM host must satisfy through a JS shim, since WASM has
/// no filesystem of its own. Adding a method here means adding it to every
/// host.
pub trait StorageProvider {
    fn list(&self, prefix: &str) -> Result<Vec<String>, Error>;
    fn read(&self, path: &str) -> Result<Vec<u8>, Error>;
    fn write(&self, path: &str, bytes: &[u8]) -> Result<(), Error>;
}

/// A device's identity within the file layout, e.g. the `<device>` in
/// `sval/ws/<hashed>/<device>.json`.
///
/// Built from caller-supplied bytes only. This crate must not mint ids or
/// read the environment (see the `Timestamp` doc comment in `types.rs`), so
/// a host (the desktop fork, a mobile app) generates its own device identity
/// once, persists it, and passes it in on every call.
#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct DeviceId([u8; 16]);

impl DeviceId {
    pub fn from_bytes(bytes: [u8; 16]) -> Self {
        Self(bytes)
    }

    pub fn as_bytes(&self) -> &[u8; 16] {
        &self.0
    }

    /// A fresh id for tests only, from
    /// [`crate::types::test_support::next_in_sequence`]. Real callers use
    /// [`DeviceId::from_bytes`] with bytes the host supplies.
    #[cfg(test)]
    #[allow(clippy::new_without_default)]
    pub fn new() -> Self {
        let mut bytes = [0xde; 16];
        bytes[8..].copy_from_slice(&crate::types::test_support::next_in_sequence().to_le_bytes());
        Self(bytes)
    }

    /// Parses the 32-character lowercase-hex form [`Display`] produces, which
    /// is also the spelling a document's version vector uses on disk (spec
    /// §6.2).
    ///
    /// [`Display`]: std::fmt::Display
    pub fn from_hex(text: &str) -> Option<Self> {
        crate::hex::decode(text)?.try_into().ok().map(Self)
    }
}

/// Serialised as hex text: a `DeviceId` is a **key** in a document's `seen`
/// map (`Document::seen`), and JSON object keys are strings. It is the same
/// spelling the file layout already uses for the
/// `<device>` in a path, so one device has one spelling everywhere.
impl serde::Serialize for DeviceId {
    fn serialize<S: serde::Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error> {
        serializer.collect_str(self)
    }
}

impl<'de> serde::Deserialize<'de> for DeviceId {
    fn deserialize<D: serde::Deserializer<'de>>(deserializer: D) -> Result<Self, D::Error> {
        let text = <std::borrow::Cow<'de, str> as serde::Deserialize>::deserialize(deserializer)?;
        DeviceId::from_hex(&text)
            .ok_or_else(|| serde::de::Error::custom(format!("not a device id: {text}")))
    }
}

impl std::fmt::Display for DeviceId {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.write_str(&crate::hex::encode(&self.0))
    }
}

/// The directory in the shared folder that holds every file Sval keeps
/// there (spec §6.2).
pub const TOP_DIR: &str = "sval";

/// Whether a folder named `name`, picked as the shared folder, is Sval's own
/// directory, so that the folder holding it is the shared folder (spec
/// §6.4). The name alone decides: what the folder holds changes as devices
/// write to it, and a test of its contents gives one pick two readings.
/// The match is exact, so a folder of the user's own named `Sval` is the
/// folder that holds `sval/`.
pub fn is_top_dir_name(name: &str) -> bool {
    name == TOP_DIR
}

/// The shared folder a pick of the `/`-separated `path` names: the folder
/// that holds it when `path` is Sval's own directory (`is_top_dir_name`),
/// and `path` otherwise. A pick of `sval` alone names the root, as empty.
pub fn shared_root_of(path: &str) -> String {
    let bare = path.trim_end_matches('/');
    let (parent, name) = bare.rsplit_once('/').unwrap_or(("", bare));
    if is_top_dir_name(name) {
        parent.to_owned()
    } else {
        path.to_owned()
    }
}

pub(crate) fn workspace_dir(key: &Key, workspace: &str) -> String {
    format!("{TOP_DIR}/ws/{}", crypto::hashed_name(key, workspace))
}

pub(crate) fn device_path(key: &Key, workspace: &str, device: DeviceId) -> String {
    format!("{}/{device}.json", workspace_dir(key, workspace))
}

/// Seals `doc` and writes it to this device's own file for `workspace`.
///
/// Never writes any other device's file, so cloud clients never see two
/// writers race on one path.
pub fn save_document<S: StorageProvider>(
    store: &S,
    key: &Key,
    device: DeviceId,
    workspace: &str,
    doc: &Document,
) -> Result<(), Error> {
    let path = device_path(key, workspace, device);
    let (_, sealed) = seal_document(key, &path, doc)?;
    store.write(&path, &sealed)
}

/// `doc` as JSON, and that JSON sealed for `path`.
pub fn seal_document(key: &Key, path: &str, doc: &Document) -> Result<(String, Vec<u8>), Error> {
    let json = doc.to_json()?;
    let sealed = crypto::seal(key, path.as_bytes(), json.as_bytes())?;
    Ok((json, sealed))
}

/// Reads back and opens this device's own file for `workspace`.
#[cfg(test)]
pub(crate) fn load_document<S: StorageProvider>(
    store: &S,
    key: &Key,
    device: DeviceId,
    workspace: &str,
) -> Result<Document, Error> {
    let path = device_path(key, workspace, device);
    let sealed = store.read(&path)?;
    let json = crypto::open(key, path.as_bytes(), &sealed)?;
    let json = String::from_utf8(json).map_err(|_| Error::NotUtf8)?;
    Document::from_json(&json)
}

/// The device whose file `path` is in the directory `dir`, if it names one:
/// a `<device>.json` directly inside it, the name [`device_path`] gives, or
/// that name with a cloud client's copy suffix before `.json`.
///
/// Sval names every file in the folder and never puts parentheses in a
/// name, so `<device> (1).json`, `<device>(1)(2).json` and
/// `<device> (conflicted copy).json` are that device's file under a name a
/// cloud client gave it. iCloud for Windows can leave a device's only
/// current file under such a name. The bytes stay sealed to the device's own
/// path, so a copy opens only if that device wrote it.
///
/// Everything else the folder holds is passed over: a conflict copy of a
/// directory beside it (`<hashed> (1)/`), a `.DS_Store`. A file with a
/// device's name that will not open is a peer's state that this key cannot
/// read, and `sync` reports it.
pub(crate) fn device_of(dir: &str, path: &str) -> Option<DeviceId> {
    let name = path
        .strip_prefix(dir)?
        .strip_prefix('/')?
        .strip_suffix(".json")?;
    let (hex, suffix) = name.split_at_checked(DEVICE_HEX_LEN)?;
    is_copy_suffix(suffix).then(|| DeviceId::from_hex(hex))?
}

/// Whether `bytes`, read from `path`, a file in the directory `dir` of the
/// shared folder's `sval/ws/`, is sealed with `key`: `Some(true)` when it
/// opens, `Some(false)` when it will not, and `None` when the file says
/// nothing about the key. A file is sealed to its device's own path, so a
/// cloud client's copy is opened as the file it copies (`device_of`).
///
/// A file that is no device's says nothing, and neither does one from a
/// newer format: [`crypto::open`] refuses it before trying the key.
pub fn sealed_with(key: &Key, dir: &str, path: &str, bytes: &[u8]) -> Option<bool> {
    let device = device_of(dir, path)?;
    let context = format!("{dir}/{device}.json");
    match crypto::open(key, context.as_bytes(), bytes) {
        Ok(_) => Some(true),
        Err(Error::SchemaTooNew { .. }) => None,
        Err(_) => Some(false),
    }
}

/// The length of a device id's hex spelling in a file name.
const DEVICE_HEX_LEN: usize = 32;

/// Whether `suffix` is nothing, or only parenthesised groups, each after
/// optional spaces: what a cloud client appends to a name it copies.
fn is_copy_suffix(mut suffix: &str) -> bool {
    loop {
        suffix = suffix.trim_start_matches(' ');
        if suffix.is_empty() {
            return true;
        }
        let Some(rest) = suffix.strip_prefix('(') else {
            return false;
        };
        let Some((inside, rest)) = rest.split_once(')') else {
            return false;
        };
        if inside.contains(['(', '/']) {
            return false;
        }
        suffix = rest;
    }
}

/// Lists every other device's file for `workspace`, with the device each
/// one's name gives, which may list one device under more than one name.
/// Only device files count (`device_of`). The listing names
/// the directory with its separator, so a sibling whose name merely starts
/// with the same characters is not inside it.
pub fn peer_files<S: StorageProvider>(
    store: &S,
    key: &Key,
    me: DeviceId,
    workspace: &str,
) -> Result<Vec<(String, DeviceId)>, Error> {
    let dir = workspace_dir(key, workspace);
    Ok(store
        .list(&format!("{dir}/"))?
        .into_iter()
        .filter_map(|path| {
            let device = device_of(&dir, &path)?;
            (device != me).then_some((path, device))
        })
        .collect())
}

/// An in-memory [`StorageProvider`], so the merge and sync tests never touch
/// a disk. Kept outside `#[cfg(test)]` so a host can use it as a
/// dependency-free backend.
#[derive(Default)]
pub struct MemoryStore {
    files: Mutex<BTreeMap<String, Vec<u8>>>,
}

impl MemoryStore {
    pub fn new() -> Self {
        Self::default()
    }
}

impl StorageProvider for MemoryStore {
    fn list(&self, prefix: &str) -> Result<Vec<String>, Error> {
        let files = self.files.lock().map_err(|_| Error::Poisoned)?;
        Ok(files
            .keys()
            .filter(|path| path.starts_with(prefix))
            .cloned()
            .collect())
    }

    fn read(&self, path: &str) -> Result<Vec<u8>, Error> {
        let files = self.files.lock().map_err(|_| Error::Poisoned)?;
        files
            .get(path)
            .cloned()
            .ok_or_else(|| Error::NotFound(path.to_string()))
    }

    fn write(&self, path: &str, bytes: &[u8]) -> Result<(), Error> {
        let mut files = self.files.lock().map_err(|_| Error::Poisoned)?;
        files.insert(path.to_string(), bytes.to_vec());
        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::types::test_support::{base_doc, test_device};

    #[test]
    fn a_device_id_has_exactly_one_spelling() {
        let canonical = "0f".repeat(16);
        assert_eq!(
            DeviceId::from_hex(&canonical),
            Some(DeviceId::from_bytes([0x0f; 16]))
        );
        // `u8::from_str_radix` accepts a leading sign, so `+f` would read as
        // `0f` and one device would answer to two names.
        assert_eq!(DeviceId::from_hex(&"+f".repeat(16)), None);
        assert_eq!(DeviceId::from_hex(&"0F".repeat(16)), None);
    }

    #[test]
    fn a_device_writes_and_reads_back_its_own_file() {
        let store = MemoryStore::new();
        let key = crate::types::test_support::test_key();
        let dev = DeviceId::new();
        let doc = base_doc();

        save_document(&store, &key, dev, "ws-1", &doc).unwrap();
        let back = load_document(&store, &key, dev, "ws-1").unwrap();

        assert_eq!(back.to_json().unwrap(), doc.to_json().unwrap());
    }

    #[test]
    fn an_own_file_that_opens_but_is_not_utf8_is_not_called_a_decryption_failure() {
        let store = MemoryStore::new();
        let key = crate::types::test_support::test_key();
        let dev = DeviceId::new();
        let path = device_path(&key, "ws-1", dev);
        let sealed = crypto::seal(&key, path.as_bytes(), &[0xff, 0xfe]).unwrap();
        store.write(&path, &sealed).unwrap();

        let err = load_document(&store, &key, dev, "ws-1").unwrap_err();

        assert!(matches!(err, Error::NotUtf8), "{err}");
    }

    #[test]
    fn a_cloud_clients_copy_names_its_device_and_nothing_else_does() {
        let dev = DeviceId::new();
        let dir = "sval/ws/abc";
        let named = |suffix: &str| device_of(dir, &format!("{dir}/{dev}{suffix}.json"));
        for suffix in [
            "",
            "(1)",
            " (1)",
            "(1)(2)(2)",
            " (2) (3)",
            " (Mac's conflicted copy 2026-12-02)",
        ] {
            assert_eq!(named(suffix), Some(dev), "{suffix:?}");
        }
        for suffix in [
            " 1", "-DESKTOP", " (1", "(1)x", "((1)", "((1))", " (1)) ", " (a/b)",
        ] {
            assert_eq!(named(suffix), None, "{suffix:?}");
        }
        assert_eq!(device_of(dir, &format!("{dir} (1)/{dev}.json")), None);
        assert_eq!(device_of(dir, &format!("{dir}/x/{dev}.json")), None);
        assert_eq!(device_of(dir, &format!("{dir}/{dev}.json.tmp")), None);
    }

    #[test]
    fn a_peers_file_says_whether_it_is_sealed_with_this_key() {
        let store = MemoryStore::new();
        let ours = crate::types::test_support::test_key();
        let theirs = Key::generate();
        let peer = DeviceId::new();
        save_document(&store, &ours, peer, "markup", &base_doc()).unwrap();
        let path = device_path(&ours, "markup", peer);
        let dir = workspace_dir(&ours, "markup");
        let bytes = store.read(&path).unwrap();

        assert_eq!(sealed_with(&ours, &dir, &path, &bytes), Some(true));
        assert_eq!(sealed_with(&theirs, &dir, &path, &bytes), Some(false));
        let copy = format!("{dir}/{peer} (1).json");
        assert_eq!(sealed_with(&ours, &dir, &copy, &bytes), Some(true));

        let other_dir = workspace_dir(&ours, "elsewhere");
        let moved = format!("{other_dir}/{peer}.json");
        assert_eq!(
            sealed_with(&ours, &other_dir, &moved, &bytes),
            Some(false),
            "a file is sealed to the directory it was written in"
        );

        assert_eq!(
            sealed_with(&ours, &dir, &format!("{dir}/.DS_Store"), &bytes),
            None
        );
        let mut newer = bytes.clone();
        newer[3] += 1;
        assert_eq!(
            sealed_with(&theirs, &dir, &path, &newer),
            None,
            "a newer format is refused before the key is tried"
        );
    }

    #[test]
    fn peers_are_listed_and_the_writers_own_file_is_excluded() {
        let store = MemoryStore::new();
        let key = crate::types::test_support::test_key();
        let (me, them) = (DeviceId::new(), DeviceId::new());
        save_document(&store, &key, me, "ws-1", &base_doc()).unwrap();
        save_document(&store, &key, them, "ws-1", &base_doc()).unwrap();

        let peers = peer_files(&store, &key, me, "ws-1").unwrap();
        assert_eq!(peers, vec![(device_path(&key, "ws-1", them), them)]);
    }

    #[test]
    fn stored_bytes_are_not_readable_plaintext() {
        let store = MemoryStore::new();
        let key = crate::types::test_support::test_key();
        let mut doc = base_doc();
        doc.add_workspace(
            "Secret Client Name",
            None,
            crate::types::test_support::test_id(),
            test_device(),
            0,
        );
        save_document(&store, &key, DeviceId::new(), "ws-1", &doc).unwrap();

        for name in store.list("").unwrap() {
            let raw = store.read(&name).unwrap();
            assert!(!String::from_utf8_lossy(&raw).contains("Secret Client Name"));
            assert!(!name.contains("Secret"));
        }
    }

    #[test]
    fn a_listing_holds_every_path_its_prefix_starts() {
        // A string prefix: a sibling file outside the directory of that name
        // is listed too, and a host's listing must answer the same way.
        let store = MemoryStore::new();
        store.write("sval/ws/abcdef/dev1.json", b"one").unwrap();
        store.write("sval/ws/abcdefg/dev2.json", b"two").unwrap();
        store.write("sval/ws/abcdef.json", b"three").unwrap();
        store.write("sval/other/dev3.json", b"four").unwrap();
        assert_eq!(
            store.list("sval/ws/abcdef").unwrap(),
            vec![
                "sval/ws/abcdef.json".to_string(),
                "sval/ws/abcdef/dev1.json".to_string(),
                "sval/ws/abcdefg/dev2.json".to_string(),
            ]
        );
    }

    /// What a cloud client leaves in and beside a document's directory, with
    /// one real peer and a copy of its file among it, and the peers `me`
    /// finds there.
    fn peers_among_what_a_cloud_client_writes<S: StorageProvider>(
        store: &S,
    ) -> Vec<(String, DeviceId)> {
        let key = Key::from_bytes(&[7u8; 32]).unwrap();
        let me = DeviceId::from_bytes([1; 16]);
        let peer = DeviceId::from_bytes([2; 16]);
        let dir = workspace_dir(&key, "ws-1");
        save_document(store, &key, me, "ws-1", &base_doc()).unwrap();
        save_document(store, &key, peer, "ws-1", &base_doc()).unwrap();
        // A conflict copy of the directory, and a device's suffix on it.
        store
            .write(&format!("{dir} (1)/{peer}.json"), b"x")
            .unwrap();
        store
            .write(&format!("{dir}-DESKTOP/{peer}.json"), b"x")
            .unwrap();
        // Finder's metadata, a copy of a peer's file and of this device's
        // own, and a folder a client made inside the directory.
        store.write(&format!("{dir}/.DS_Store"), b"x").unwrap();
        store
            .write(&format!("{dir}/{peer} (1).json"), b"x")
            .unwrap();
        store.write(&format!("{dir}/{me} (1).json"), b"x").unwrap();
        store
            .write(&format!("{dir}/old/{peer}.json"), b"x")
            .unwrap();
        peer_files(store, &key, me, "ws-1").unwrap()
    }

    #[test]
    fn only_a_peers_files_are_a_peer_whatever_else_the_folder_holds() {
        let key = Key::from_bytes(&[7u8; 32]).unwrap();
        let peer = DeviceId::from_bytes([2; 16]);
        let path = device_path(&key, "ws-1", peer);
        let expected = vec![(path.replace(".json", " (1).json"), peer), (path, peer)];
        assert_eq!(
            peers_among_what_a_cloud_client_writes(&MemoryStore::new()),
            expected
        );
    }

    #[test]
    fn only_a_folder_named_exactly_sval_is_svals_own_directory() {
        assert!(is_top_dir_name("sval"));
        for name in [
            "Sval",
            "SVAL",
            "sval ",
            " sval",
            "sval.backup",
            "my sval",
            "",
            "ws",
        ] {
            assert!(!is_top_dir_name(name), "{name:?}");
        }
    }

    #[test]
    fn a_pick_of_svals_own_directory_names_the_folder_that_holds_it() {
        for (picked, root) in [
            // Dropbox's spelling, from the root of the user's Dropbox.
            ("/Sval/sval", "/Sval"),
            ("/Sval/sval/", "/Sval"),
            ("/sval", ""),
            ("/sval/", ""),
            // An SMB share's, relative to the share.
            ("Sval/sval", "Sval"),
            ("Backups/Browsers/sval", "Backups/Browsers"),
            ("sval", ""),
            ("sval/", ""),
            // A device's own absolute path.
            (
                "/Users/me/Library/Mobile Documents/com~apple~CloudDocs/Sval/sval",
                "/Users/me/Library/Mobile Documents/com~apple~CloudDocs/Sval",
            ),
            // A user's folder named `sval` is Sval's directory whatever it
            // holds: every device reads the pick the same way.
            ("/Users/me/Dropbox/sval", "/Users/me/Dropbox"),
            // A `sval` folder inside Sval's own: its parent is the pick.
            ("/Sval/sval/sval", "/Sval/sval"),
        ] {
            assert_eq!(shared_root_of(picked), root, "{picked:?}");
        }
    }

    #[test]
    fn a_pick_of_any_other_folder_is_the_shared_folder_as_picked() {
        for picked in [
            "/Sval",
            "/Sval/",
            "Sval",
            "",
            "/",
            "/Users/me/Dropbox",
            "/Users/me/SVAL",
            "/sval/ws",
            "/sval/Sval",
            "/svalbak",
            "sval/pair",
        ] {
            assert_eq!(shared_root_of(picked), picked, "{picked:?}");
        }
    }

    #[test]
    fn workspaces_live_in_svals_own_directory() {
        let key = crate::types::test_support::test_key();
        assert!(workspace_dir(&key, "x").starts_with(&format!("{TOP_DIR}/ws/")));
    }

    #[test]
    fn a_corrupt_file_is_an_error_not_a_panic() {
        let store = MemoryStore::new();
        let key = crate::types::test_support::test_key();
        let dev = DeviceId::new();
        store
            .write(&device_path(&key, "x", dev), b"not encrypted json at all")
            .unwrap();

        let err = load_document(&store, &key, dev, "x").unwrap_err();
        assert!(
            matches!(err, Error::DecryptionFailed),
            "expected DecryptionFailed, got {err:?}"
        );
    }
}
