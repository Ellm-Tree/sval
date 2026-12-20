// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! Devices on different builds of the sync engine, sharing one folder.
//!
//! [`OldDevice`] drives the engine a release shipped (vendored by
//! `scripts/vendor-old-engine.sh`) and [`NewDevice`] drives this checkout's.
//! Both keep the state a real device keeps: a document in memory, a profile
//! store holding the device's own file, and the [`Folder`] every device
//! shares, and the [`FileCopies`](sval_core::sync::FileCopies) a host keeps
//! beside each document, which a pass reads back in place of decrypting the
//! same bytes again. [`Device::update`] replaces an old device with a new one
//! on the same profile and device id, with a fresh document and fresh
//! copies, as an app update's restart does.
//!
//! Every device holds one document, `tree`, and starts with the workspace
//! [`WORKSPACE`], so tabs have a parent that all devices agree on. The tests
//! pass each edit's time, so a clock reads whatever a test needs.

use std::collections::{BTreeMap, BTreeSet};
use std::sync::{Arc, Mutex};

pub use uuid::Uuid;

pub mod sim;

/// The workspace every device starts with.
pub const WORKSPACE: Uuid = Uuid::from_u128(1);

/// The time a device stamps its starting workspace with.
const SEEDED_AT: u64 = 1;

/// The name of the one document each device syncs.
const DOCUMENT: &str = "tree";

/// The key every device in a fleet shares, as paired devices do.
const KEY: [u8; 32] = [7; 32];

/// A set of files that both engines read and write as a `StorageProvider`.
/// Clones share the files.
#[derive(Clone, Default)]
pub struct Store {
    files: Arc<Mutex<BTreeMap<String, Vec<u8>>>>,
    /// Paths a listing leaves out, as a cloud client's does before a file
    /// has arrived.
    hidden: Arc<Mutex<BTreeSet<String>>>,
    /// Paths a listing shows and a read fails on, as a cloud client's
    /// placeholder for a file not yet downloaded does.
    unreadable: Arc<Mutex<BTreeSet<String>>>,
    /// Older bytes a read returns in place of a file's, as a cloud client
    /// that has not yet downloaded its latest version does.
    stale: Arc<Mutex<BTreeMap<String, Vec<u8>>>>,
    /// The fault a later write meets ([`Store::fault_at`]).
    fault: Arc<Mutex<Option<(usize, Fault)>>>,
    /// Whether the armed fault has struck since [`Store::fault_at`].
    struck: Arc<Mutex<bool>>,
    /// How many writes have landed here.
    written: Arc<Mutex<usize>>,
}

/// What goes wrong at a write [`Store::fault_at`] names.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Fault {
    /// The write lands, and the device stops before anything after it.
    StopAfter,
    /// The pass is lost: the write never lands, and the engine is told it
    /// did, as when the app is killed before the file reaches the disk.
    Lost,
    /// The write fails with a storage error.
    Error,
}

impl Store {
    /// Arms `fault` for the write `nth` writes from now, the next being `0`.
    /// It strikes once.
    pub fn fault_at(&self, nth: usize, fault: Fault) {
        *self.fault.lock().expect("no panics") = Some((nth, fault));
        *self.struck.lock().expect("no panics") = false;
    }

    /// Whether the fault [`Store::fault_at`] armed has struck, and so the
    /// device that met it has to start again.
    pub fn fault_struck(&self) -> bool {
        *self.struck.lock().expect("no panics")
    }

    /// How many writes have landed here.
    pub fn writes(&self) -> usize {
        *self.written.lock().expect("no panics")
    }

    /// Removes the file at `path`, if there is one.
    pub fn remove(&self, path: &str) {
        self.files
            .lock()
            .expect("no test panics holding the files")
            .remove(path);
    }

    /// Renames device `number`'s `.loro` file to `<path>.damaged-<at>`, as a
    /// host sets aside its own file that has stayed unreadable.
    pub fn set_aside_loro_of(&self, number: u8, at: u64) {
        let path = loro_path(number);
        let mut files = self.files.lock().expect("no test panics holding the files");
        let bytes = files
            .remove(&path)
            .expect("the device has a .loro file here");
        files.insert(format!("{path}.damaged-{at}"), bytes);
    }

    /// Device `number`'s `.premigration` copy here, or `None`.
    pub fn premigration_of(&self, number: u8) -> Option<Vec<u8>> {
        let device = sval_core::store::DeviceId::from_bytes([number; 16]);
        let path = sval_core::store::premigration_path(&key(), DOCUMENT, device);
        self.files
            .lock()
            .expect("no test panics holding the files")
            .get(&path)
            .cloned()
    }

    /// The paths here of device `number`'s Loro files: its `.loro` file and
    /// every file whose name extends it.
    pub fn loro_files_of(&self, number: u8) -> Vec<String> {
        let path = loro_path(number);
        self.paths()
            .into_iter()
            .filter(|held| *held == path || held.starts_with(&format!("{path}.")))
            .collect()
    }

    /// Puts device `number`'s document here back as it was before it moved
    /// to Loro, as a host does for Restore Sync Data From Before the Update:
    /// each copy in the engine's plan written, then each file it names
    /// removed, in order. This store keeps no host files named after the
    /// `.loro` file.
    pub fn restore_from_before_update_of(&self, number: u8) {
        use sval_core::store::StorageProvider as _;
        let device = sval_core::store::DeviceId::from_bytes([number; 16]);
        let dir = sval_core::store::workspace_dir(&key(), DOCUMENT);
        let plan = sval_core::store::restore_plan(&dir, device, &self.paths());
        assert!(plan.copies.is_empty(), "no host file is named after it");
        for (from, to) in plan.restore {
            let bytes = self.read(&from).expect("the plan names a file here");
            self.write(&to, &bytes).expect("a memory store writes");
        }
        for path in plan.remove {
            self.remove(&path);
        }
    }

    /// Leaves device `number`'s `.loro` file out of every listing until
    /// [`Store::reveal`].
    pub fn hide_loro_of(&self, number: u8) {
        self.hidden
            .lock()
            .expect("no test panics holding the hidden paths")
            .insert(loro_path(number));
    }

    /// Leaves device `number`'s `.json` file out of every listing until
    /// [`Store::reveal`].
    pub fn hide_json_of(&self, number: u8) {
        let device = sval_core::store::DeviceId::from_bytes([number; 16]);
        self.hidden
            .lock()
            .expect("no test panics holding the hidden paths")
            .insert(sval_core::store::device_path(&key(), DOCUMENT, device));
    }

    /// Fails every read of device `number`'s `.loro` file until
    /// [`Store::reveal`], while listings still show it.
    pub fn break_loro_of(&self, number: u8) {
        self.unreadable
            .lock()
            .expect("no test panics holding the unreadable paths")
            .insert(loro_path(number));
    }

    /// Overwrites device `number`'s `.loro` file with bytes no engine
    /// opens, as a damaged file is.
    pub fn damage_loro_of(&self, number: u8) {
        use sval_core::store::StorageProvider as _;
        self.write(&loro_path(number), b"damaged")
            .expect("a memory store writes");
    }

    /// Deletes device `number`'s `.premigration` copy, as a host does once
    /// the pass offers it.
    pub fn delete_premigration_of(&self, number: u8) {
        let device = sval_core::store::DeviceId::from_bytes([number; 16]);
        let path = sval_core::store::premigration_path(&key(), DOCUMENT, device);
        self.files
            .lock()
            .expect("no test panics holding the files")
            .remove(&path);
    }

    /// Whether device `number`'s `.premigration` copy is here.
    pub fn has_premigration_of(&self, number: u8) -> bool {
        let device = sval_core::store::DeviceId::from_bytes([number; 16]);
        let path = sval_core::store::premigration_path(&key(), DOCUMENT, device);
        self.paths().contains(&path)
    }

    /// Device `number`'s `.loro` file as it is now, for
    /// [`Store::serve_stale_loro_of`].
    pub fn loro_of(&self, number: u8) -> Vec<u8> {
        use sval_core::store::StorageProvider as _;
        self.read(&loro_path(number))
            .expect("the device has a .loro file here")
    }

    /// Returns `bytes` for every read of device `number`'s `.loro` file
    /// until [`Store::reveal`], whatever is written there.
    pub fn serve_stale_loro_of(&self, number: u8, bytes: Vec<u8>) {
        self.stale
            .lock()
            .expect("no panics")
            .insert(loro_path(number), bytes);
    }

    /// Deletes every file here, as deleting an app deletes its profile.
    pub fn clear(&self) {
        self.files
            .lock()
            .expect("no test panics holding the files")
            .clear();
    }

    /// Device `number`'s `.json` file here, as it is now, or `None`.
    pub fn json_of(&self, number: u8) -> Option<Vec<u8>> {
        let device = sval_core::store::DeviceId::from_bytes([number; 16]);
        let path = sval_core::store::device_path(&key(), DOCUMENT, device);
        self.files
            .lock()
            .expect("no test panics holding the files")
            .get(&path)
            .cloned()
    }

    /// Device `number`'s `.loro` file here, as it is now, or `None`.
    pub fn loro_bytes_of(&self, number: u8) -> Option<Vec<u8>> {
        self.files
            .lock()
            .expect("no test panics holding the files")
            .get(&loro_path(number))
            .cloned()
    }

    /// Whether device `number`'s `.loro` file is here.
    pub fn has_loro_of(&self, number: u8) -> bool {
        self.paths().contains(&loro_path(number))
    }

    /// Whether device `number`'s `.json` file is here and in the old
    /// format, so the shipped release reads it.
    pub fn has_old_json_of(&self, number: u8) -> bool {
        let device = sval_core::store::DeviceId::from_bytes([number; 16]);
        let json = sval_core::store::device_path(&key(), DOCUMENT, device);
        self.paths().contains(&json) && !self.json_is_stub_of(number)
    }

    /// Whether device `number`'s `.loro` file is here, listings show it,
    /// and it reads.
    pub fn shows_loro_of(&self, number: u8) -> bool {
        let path = loro_path(number);
        self.has_loro_of(number)
            && !self.is_hidden(&path)
            && !self
                .unreadable
                .lock()
                .expect("no test panics holding the unreadable paths")
                .contains(&path)
    }

    /// Whether device `number`'s `.json` file is here, listings show it,
    /// and it is in the old format.
    pub fn shows_old_json_of(&self, number: u8) -> bool {
        let device = sval_core::store::DeviceId::from_bytes([number; 16]);
        let json = sval_core::store::device_path(&key(), DOCUMENT, device);
        self.has_old_json_of(number) && !self.is_hidden(&json)
    }

    fn is_hidden(&self, path: &str) -> bool {
        self.hidden
            .lock()
            .expect("no test panics holding the hidden paths")
            .contains(path)
    }

    /// Shows and reads every file again.
    pub fn reveal(&self) {
        self.hidden.lock().expect("no panics").clear();
        self.unreadable.lock().expect("no panics").clear();
        self.stale.lock().expect("no panics").clear();
    }

    /// Replaces device `number`'s `.json` file with the stub a device that
    /// has moved to Loro leaves there. Panics if the device has none here.
    pub fn stub_json_of(&self, number: u8) {
        use sval_core::store::{DeviceId, StorageProvider as _};
        let key = key();
        let device = DeviceId::from_bytes([number; 16]);
        let json = sval_core::store::device_path(&key, DOCUMENT, device);
        self.read(&json).expect("the device has a .json file here");
        let stub = sval_core::crypto::stub(&key, &json).expect("a stub seals");
        self.write(&json, &stub).expect("a memory store writes");
    }

    /// Whether device `number`'s `.json` file here is the stub a device that
    /// has moved to Loro leaves, which the shipped release skips as a file
    /// from a newer build. Panics if the device has none here.
    pub fn json_is_stub_of(&self, number: u8) -> bool {
        use sval_core::store::{DeviceId, StorageProvider as _};
        let key = key();
        let device = DeviceId::from_bytes([number; 16]);
        let json = sval_core::store::device_path(&key, DOCUMENT, device);
        let sealed = self.read(&json).expect("the device has a .json file here");
        matches!(
            sval_core::crypto::open_format(&key, json.as_bytes(), &sealed),
            Ok((sval_core::crypto::Format::Loro, _))
        )
    }

    /// The paths of every file held, in order.
    pub fn paths(&self) -> Vec<String> {
        self.files
            .lock()
            .expect("no test panics holding the files")
            .keys()
            .cloned()
            .collect()
    }

    /// Leaves in this store what a device that has moved to Loro leaves for
    /// device `number`: a `.premigration` copy of its `.json`, its `.loro`
    /// file, and a stub at the `.json` path. The `.loro` file's snapshot is
    /// placeholder bytes, which no old engine reads. Panics if the device has no `.json` file here.
    pub fn leave_for_loro(&self, number: u8) {
        use sval_core::store::{DeviceId, StorageProvider as _};
        let key = key();
        let device = DeviceId::from_bytes([number; 16]);
        let json = sval_core::store::device_path(&key, DOCUMENT, device);
        let loro = sval_core::store::loro_path(&key, DOCUMENT, device);
        let backup = sval_core::store::premigration_path(&key, DOCUMENT, device);
        let bytes = self.read(&json).expect("the device has a .json file here");
        self.write(&backup, &bytes).expect("a memory store writes");
        let file = sval_core::loro_file::LoroFile {
            snapshot: b"placeholder".to_vec(),
            local: Vec::new(),
            vv: Default::default(),
            seen: Default::default(),
            old_view: None,
        };
        let sealed = sval_core::loro_file::seal(&key, &loro, &file).expect("a file seals");
        self.write(&loro, &sealed).expect("a memory store writes");
        let stub = sval_core::crypto::stub(&key, &json).expect("a stub seals");
        self.write(&json, &stub).expect("a memory store writes");
    }
}

fn loro_path(number: u8) -> String {
    let device = sval_core::store::DeviceId::from_bytes([number; 16]);
    sval_core::store::loro_path(&key(), DOCUMENT, device)
}

fn key() -> sval_core::crypto::Key {
    sval_core::crypto::Key::from_bytes(&KEY).expect("the key is 32 bytes")
}

macro_rules! storage_provider {
    ($engine:ident) => {
        impl $engine::store::StorageProvider for Store {
            fn list(&self, prefix: &str) -> Result<Vec<String>, $engine::types::Error> {
                let files = self
                    .files
                    .lock()
                    .map_err(|_| $engine::types::Error::Poisoned)?;
                let hidden = self
                    .hidden
                    .lock()
                    .map_err(|_| $engine::types::Error::Poisoned)?;
                Ok(files
                    .keys()
                    .filter(|path| path.starts_with(prefix) && !hidden.contains(*path))
                    .cloned()
                    .collect())
            }

            fn read(&self, path: &str) -> Result<Vec<u8>, $engine::types::Error> {
                let files = self
                    .files
                    .lock()
                    .map_err(|_| $engine::types::Error::Poisoned)?;
                let unreadable = self
                    .unreadable
                    .lock()
                    .map_err(|_| $engine::types::Error::Poisoned)?;
                if unreadable.contains(path) {
                    return Err($engine::types::Error::Io(std::io::Error::other(
                        "not downloaded",
                    )));
                }
                if let Some(bytes) = self
                    .stale
                    .lock()
                    .map_err(|_| $engine::types::Error::Poisoned)?
                    .get(path)
                {
                    return Ok(bytes.clone());
                }
                files
                    .get(path)
                    .cloned()
                    .ok_or_else(|| $engine::types::Error::NotFound(path.to_string()))
            }

            fn write(&self, path: &str, bytes: &[u8]) -> Result<(), $engine::types::Error> {
                let mut fault = self
                    .fault
                    .lock()
                    .map_err(|_| $engine::types::Error::Poisoned)?;
                let strikes = match fault.as_mut() {
                    Some((0, kind)) => {
                        let kind = *kind;
                        *fault = None;
                        Some(kind)
                    }
                    Some((nth, _)) => {
                        *nth -= 1;
                        None
                    }
                    None => None,
                };
                drop(fault);
                if let Some(kind) = strikes {
                    *self
                        .struck
                        .lock()
                        .map_err(|_| $engine::types::Error::Poisoned)? = true;
                    match kind {
                        Fault::Lost => return Ok(()),
                        Fault::Error => {
                            return Err($engine::types::Error::Io(std::io::Error::other(
                                "the disk refused the write",
                            )));
                        }
                        Fault::StopAfter => {}
                    }
                }
                let mut files = self
                    .files
                    .lock()
                    .map_err(|_| $engine::types::Error::Poisoned)?;
                files.insert(path.to_string(), bytes.to_vec());
                *self
                    .written
                    .lock()
                    .map_err(|_| $engine::types::Error::Poisoned)? += 1;
                Ok(())
            }
        }
    };
}

storage_provider!(sval_core);
storage_provider!(sval_core_old);

/// The shared folder and each device's profile store. Clones share both.
#[derive(Clone, Default)]
pub struct Folder {
    shared: Store,
    profiles: Arc<Mutex<BTreeMap<u8, Store>>>,
}

impl Folder {
    pub fn new() -> Self {
        Self::default()
    }

    /// The store every device syncs its shared pass through.
    pub fn shared(&self) -> Store {
        self.shared.clone()
    }

    /// Device `device`'s own profile store, the same one on every call. It
    /// outlives an update, as a profile does.
    pub fn profile(&self, device: u8) -> Store {
        self.profiles
            .lock()
            .expect("no test panics holding the profile list")
            .entry(device)
            .or_default()
            .clone()
    }

    /// A folder of its own holding a copy of every file here, each
    /// listed and readable, for running a fleet on beside this one.
    pub fn copy(&self) -> Folder {
        let copy = |store: &Store| Store {
            files: Arc::new(Mutex::new(
                store
                    .files
                    .lock()
                    .expect("no test panics holding the files")
                    .clone(),
            )),
            ..Store::default()
        };
        let profiles = self
            .profiles
            .lock()
            .expect("no test panics holding the profile list")
            .iter()
            .map(|(number, store)| (*number, copy(store)))
            .collect();
        Folder {
            shared: copy(&self.shared),
            profiles: Arc::new(Mutex::new(profiles)),
        }
    }
}

/// What a sync pass reported, in the terms both engines share.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Report {
    /// Files read and merged, this device's own included.
    pub merged: usize,
    /// Files that could not be decrypted or parsed.
    pub errors: usize,
    /// Files skipped for a schema or format newer than the engine reads.
    pub schema_too_new: usize,
    /// Whether the pass left this device's own file alone because it could
    /// not read what the file holds.
    pub refused_write: bool,
}

/// What a device holds of one node, in the terms both engines share, for
/// comparing devices.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Held {
    /// Whether the node is a tab, as against a group or a workspace.
    pub tab: bool,
    /// Whether the node is a workspace.
    pub workspace: bool,
    pub parent: Option<Uuid>,
    /// The node's place among its siblings.
    pub order: String,
    pub name: String,
    pub url: Option<String>,
    pub pinned: bool,
}

/// Which copy a sync pass reads and writes.
#[derive(Clone, Copy)]
enum Pass {
    Profile,
    Shared,
}

/// `$retention`, when given, is the Archive retention the shipped release's
/// pass takes before its target, an argument this checkout's pass lacks.
macro_rules! engine_device {
    ($(#[$meta:meta])* $name:ident, $engine:ident $(, $retention:expr)?) => {
        $(#[$meta])*
        pub struct $name {
            number: u8,
            id: $engine::store::DeviceId,
            key: $engine::crypto::Key,
            doc: $engine::types::Document,
            copies: $engine::sync::FileCopies,
            folder: Folder,
        }

        impl $name {
            /// A device with number `number`, holding [`WORKSPACE`] and
            /// nothing else, on a profile with no file of its own.
            pub fn new(folder: &Folder, number: u8) -> Self {
                let mut device = Self::resume(folder, number);
                device
                    .doc
                    .add_workspace("Work", None, WORKSPACE, device.id, SEEDED_AT);
                device
            }

            /// A device with number `number` that starts from an empty
            /// document, as the engine does when an app starts. Its first
            /// profile pass reads its own file back.
            pub fn resume(folder: &Folder, number: u8) -> Self {
                Self {
                    number,
                    id: $engine::store::DeviceId::from_bytes([number; 16]),
                    key: $engine::crypto::Key::from_bytes(&KEY).expect("the key is 32 bytes"),
                    doc: $engine::types::Document::new(),
                    copies: $engine::sync::FileCopies::default(),
                    folder: folder.clone(),
                }
            }

            /// Opens a group in [`WORKSPACE`], at `now`.
            pub fn open_group(&mut self, id: Uuid, now: u64) {
                self.doc
                    .add_group(WORKSPACE, "Group", None, id, self.id, now);
            }

            /// Opens a tab under `parent`, at `now`.
            pub fn open_tab(&mut self, id: Uuid, parent: Uuid, now: u64) {
                self.doc.add_tab(
                    parent,
                    "Tab",
                    format!("https://example.test/{id}"),
                    id,
                    self.id,
                    now,
                );
            }

            /// Opens a tab under `parent` that stays on this device: it is
            /// kept in the profile's file and left out of the shared
            /// folder's.
            pub fn open_local_tab(&mut self, id: Uuid, parent: Uuid, now: u64) {
                self.open_tab(id, parent, now);
                self.doc
                    .node_mut(id)
                    .expect("the tab was just opened")
                    .content
                    .local = true;
            }

            /// Closes the tab, group or split `id`.
            pub fn close(&mut self, id: Uuid) {
                self.doc.remove(id);
            }

            /// Renames `id` to `name`, at `now`.
            pub fn rename(&mut self, id: Uuid, name: &str, now: u64) {
                self.doc.rename(id, name, self.id, now);
            }

            /// Moves `id` under `parent`, at `now`.
            pub fn move_to(&mut self, id: Uuid, parent: Uuid, now: u64) {
                $engine::tree::move_node(&mut self.doc, id, parent, None, None, self.id, now)
                    .expect("the test moves a node somewhere it can go");
            }

            /// Moves `id` under `parent`, at `now`, if this device's document
            /// lets it: both are there and the move makes no cycle. Returns
            /// whether it moved.
            pub fn try_move_to(&mut self, id: Uuid, parent: Uuid, now: u64) -> bool {
                $engine::tree::move_node(&mut self.doc, id, parent, None, None, self.id, now)
                    .is_ok()
            }

            /// Pins `id`, or unpins it if it is pinned, at `now`.
            pub fn toggle_pin(&mut self, id: Uuid, now: u64) {
                if let Some(node) = self.doc.node_mut(id) {
                    node.lifecycle.pinned = !node.lifecycle.pinned;
                    node.lifecycle_at = now;
                    node.lifecycle_by = Some(self.id);
                }
            }

            /// Whether this device's absence of `id`, were it to close it
            /// now, would leave some other device's write to it uncovered:
            /// a write stamped later than this device's watermark of its
            /// writer, or one with no writer. The old format's absence rule
            /// closes nothing then. This device's own writes count as
            /// covered.
            pub fn misses_a_write_to(&self, id: Uuid) -> bool {
                self.doc.node(id).is_some_and(|node| {
                    node.attributions()
                        .iter()
                        .filter(|(by, at)| !(*at == 0 && by.is_none()))
                        .any(|(by, at)| match by {
                            None => true,
                            Some(writer) if *writer == self.id => false,
                            Some(writer) => self.doc.seen.get(writer).is_none_or(|seen| seen < at),
                        })
                })
            }

            /// Every node this device's document holds.
            pub fn nodes(&self) -> BTreeMap<Uuid, Held> {
                self.doc
                    .nodes
                    .iter()
                    .map(|(id, node)| {
                        let held = Held {
                            tab: node.kind == $engine::types::NodeKind::Tab,
                            workspace: node.kind == $engine::types::NodeKind::Workspace,
                            parent: node.placement.parent,
                            order: node.placement.order.to_string(),
                            name: node.content.name.clone(),
                            url: node.content.url.clone(),
                            pinned: node.lifecycle.pinned,
                        };
                        (*id, held)
                    })
                    .collect()
            }

            /// One pass over this device's own file in its profile.
            pub fn sync_profile(&mut self, now: u64) -> Report {
                self.sync(Pass::Profile, now, None)
            }

            /// One pass over the shared folder.
            pub fn sync_shared(&mut self, now: u64) -> Report {
                self.sync(Pass::Shared, now, None)
            }

            /// [`Self::sync_profile`] as the desktop host runs the pass when
            /// the device's first time reading arrives, at `clamp_from`.
            pub fn sync_profile_clamped(&mut self, now: u64, clamp_from: u64) -> Report {
                self.sync(Pass::Profile, now, Some(clamp_from))
            }

            /// [`Self::sync_shared`] with a first time reading at
            /// `clamp_from`.
            pub fn sync_shared_clamped(&mut self, now: u64, clamp_from: u64) -> Report {
                self.sync(Pass::Shared, now, Some(clamp_from))
            }

            fn sync(&mut self, pass: Pass, now: u64, clamp_from: Option<u64>) -> Report {
                self.try_sync(pass, now, clamp_from)
                    .expect("a memory store does not fail")
            }

            /// [`Self::sync_profile`], with what failed when the pass fails.
            pub fn try_sync_profile(&mut self, now: u64) -> Result<Report, String> {
                self.try_sync(Pass::Profile, now, None)
            }

            /// [`Self::sync_shared`], with what failed when the pass fails.
            pub fn try_sync_shared(&mut self, now: u64) -> Result<Report, String> {
                self.try_sync(Pass::Shared, now, None)
            }

            fn try_sync(
                &mut self,
                pass: Pass,
                now: u64,
                clamp_from: Option<u64>,
            ) -> Result<Report, String> {
                let (store, target) = match pass {
                    Pass::Profile => (
                        self.folder.profile(self.number),
                        $engine::sync::Target::Profile,
                    ),
                    Pass::Shared => (self.folder.shared(), $engine::sync::Target::Shared),
                };
                let report = $engine::sync::sync_remembering(
                    &store,
                    &self.key,
                    self.id,
                    DOCUMENT,
                    &mut self.doc,
                    now,
                    $($retention,)?
                    target,
                    clamp_from,
                    &mut self.copies,
                )
                .map_err(|err| err.to_string())?;
                Ok(Report {
                    merged: report.merged,
                    errors: report.errors.len(),
                    schema_too_new: report.schema_too_new.len(),
                    refused_write: report.refused_write,
                })
            }

            /// The name of `id`, or `None` when this device holds no such
            /// node.
            pub fn name_of(&self, id: Uuid) -> Option<String> {
                self.doc.node(id).map(|node| node.content.name.clone())
            }

            /// The parent of `id`, or `None` when this device holds no such
            /// node or it is a root.
            pub fn parent_of(&self, id: Uuid) -> Option<Uuid> {
                self.doc.node(id).and_then(|node| node.placement.parent)
            }

            /// The nodes this device's document marks as staying on the
            /// device.
            pub fn local_ids(&self) -> BTreeSet<Uuid> {
                self.doc
                    .nodes
                    .iter()
                    .filter(|(_, node)| node.content.local)
                    .map(|(id, _)| *id)
                    .collect()
            }

            /// The tabs this device's document holds, local ones included.
            pub fn open_ids(&self) -> BTreeSet<Uuid> {
                self.doc
                    .nodes
                    .iter()
                    .filter(|(_, node)| node.kind == $engine::types::NodeKind::Tab)
                    .map(|(id, _)| *id)
                    .collect()
            }
        }
    };
}

engine_device!(
    /// A device running the engine a release shipped.
    OldDevice,
    sval_core_old,
    None
);
engine_device!(
    /// A device running this checkout's engine.
    NewDevice,
    sval_core
);

impl NewDevice {
    /// [`NewDevice::resume`] as a host of this build runs it, moving each
    /// document still in the old format to Loro.
    pub fn resume_moving(folder: &Folder, number: u8) -> Self {
        let mut device = Self::resume(folder, number);
        device.copies.set_moves_to_loro(true);
        device
    }

    /// [`NewDevice::resume_moving`] with its Loro peer pinned to `peer`, so
    /// a run repeats exactly. A real host draws a new one at each start.
    pub fn resume_moving_with_peer(folder: &Folder, number: u8, peer: u64) -> Self {
        let mut device = Self::resume(folder, number);
        device.copies = sval_core::sync::FileCopies::with_peer(peer);
        device.copies.set_moves_to_loro(true);
        device
    }
}

/// A device on either engine.
pub enum Device {
    Old(OldDevice),
    New(NewDevice),
}

macro_rules! each {
    ($self:ident, $device:ident => $body:expr) => {
        match $self {
            Device::Old($device) => $body,
            Device::New($device) => $body,
        }
    };
}

impl Device {
    /// Turns an old device into a new one on the same profile and device id,
    /// as an update does: the new engine starts from an empty document and
    /// its first profile pass reads the device's own file back. Panics for a
    /// device already on the new engine.
    pub fn update(&mut self) {
        let Device::Old(old) = self else {
            panic!("only a device on the old engine can update");
        };
        *self = Device::New(NewDevice::resume(&old.folder, old.number));
    }

    /// Gives a device on the new engine the timer time its
    /// passes judge a quiet or gone peer by. Panics for a device on the old
    /// engine, which has no such time.
    pub fn set_timer_now(&mut self, at: Option<u64>) {
        let Device::New(new) = self else {
            panic!("only the new engine takes a timer time");
        };
        new.copies.set_timer_now(at);
    }

    /// [`Device::update`] to a build that moves the device's document to
    /// Loro.
    pub fn update_to_loro(&mut self) {
        let Device::Old(old) = self else {
            panic!("only a device on the old engine can update");
        };
        *self = Device::New(NewDevice::resume_moving(&old.folder, old.number));
    }

    /// [`Device::update_to_loro`] with the new session's Loro peer pinned
    /// to `peer`.
    pub fn update_to_loro_with_peer(&mut self, peer: u64) {
        let Device::Old(old) = self else {
            panic!("only a device on the old engine can update");
        };
        *self = Device::New(NewDevice::resume_moving_with_peer(
            &old.folder,
            old.number,
            peer,
        ));
    }

    /// Starts the device again on the engine it runs, from what its profile
    /// holds, as the app does after a crash: what it held only in memory is
    /// gone. A device on the new engine takes `peer` as its new session's
    /// Loro peer.
    pub fn restart(&mut self, peer: u64) {
        *self = match self {
            Device::Old(old) => Device::Old(OldDevice::resume(&old.folder, old.number)),
            Device::New(new) => Device::New(NewDevice::resume_moving_with_peer(
                &new.folder,
                new.number,
                peer,
            )),
        };
    }

    /// Whether the device's profile holds its own `.loro` file: the device
    /// runs the new engine and its document has moved to Loro.
    pub fn on_loro(&self) -> bool {
        let Device::New(new) = self else {
            return false;
        };
        new.folder
            .profile(new.number)
            .paths()
            .contains(&loro_path(new.number))
    }

    /// Whether the device's profile holds its move to Loro and the move has
    /// yet to meet the folder: its profile's `.loro` file still keeps the
    /// old view the move carries there. Until then its passes over the
    /// folder run the old format.
    pub fn waits_to_meet_folder(&self) -> bool {
        use sval_core::store::StorageProvider as _;
        let Device::New(new) = self else {
            return false;
        };
        let path = loro_path(new.number);
        new.folder
            .profile(new.number)
            .read(&path)
            .ok()
            .and_then(|sealed| sval_core::loro_file::open(&key(), &path, &sealed).ok())
            .is_some_and(|file| file.old_view.is_some())
    }

    /// Restore Sync Data From Before the Update, as a host runs it: the
    /// shared folder's files of the device first, then its profile's, then
    /// the app starts again on the same build, taking `peer` as its new
    /// session's Loro peer. Panics for a device on the old engine.
    pub fn restore_from_before_update(&mut self, peer: u64) {
        let Device::New(new) = self else {
            panic!("only a device on the new engine has a move to undo");
        };
        new.folder
            .shared()
            .restore_from_before_update_of(new.number);
        new.folder
            .profile(new.number)
            .restore_from_before_update_of(new.number);
        self.restart(peer);
    }

    /// Turns a device on the new engine back into one on the old, on the
    /// same profile and device id, as installing the older release again
    /// does. Panics for a device already on the old engine.
    pub fn downgrade(&mut self) {
        let Device::New(new) = self else {
            panic!("only a device on the new engine can go back");
        };
        *self = Device::Old(OldDevice::resume(&new.folder, new.number));
    }

    pub fn open_group(&mut self, id: Uuid, now: u64) {
        each!(self, d => d.open_group(id, now))
    }

    pub fn open_tab(&mut self, id: Uuid, parent: Uuid, now: u64) {
        each!(self, d => d.open_tab(id, parent, now))
    }

    pub fn open_local_tab(&mut self, id: Uuid, parent: Uuid, now: u64) {
        each!(self, d => d.open_local_tab(id, parent, now))
    }

    pub fn close(&mut self, id: Uuid) {
        each!(self, d => d.close(id))
    }

    pub fn rename(&mut self, id: Uuid, name: &str, now: u64) {
        each!(self, d => d.rename(id, name, now))
    }

    pub fn move_to(&mut self, id: Uuid, parent: Uuid, now: u64) {
        each!(self, d => d.move_to(id, parent, now))
    }

    pub fn sync_profile(&mut self, now: u64) -> Report {
        each!(self, d => d.sync_profile(now))
    }

    pub fn sync_shared(&mut self, now: u64) -> Report {
        each!(self, d => d.sync_shared(now))
    }

    pub fn try_sync_profile(&mut self, now: u64) -> Result<Report, String> {
        each!(self, d => d.try_sync_profile(now))
    }

    pub fn try_sync_shared(&mut self, now: u64) -> Result<Report, String> {
        each!(self, d => d.try_sync_shared(now))
    }

    pub fn sync_profile_clamped(&mut self, now: u64, clamp_from: u64) -> Report {
        each!(self, d => d.sync_profile_clamped(now, clamp_from))
    }

    pub fn sync_shared_clamped(&mut self, now: u64, clamp_from: u64) -> Report {
        each!(self, d => d.sync_shared_clamped(now, clamp_from))
    }

    pub fn name_of(&self, id: Uuid) -> Option<String> {
        each!(self, d => d.name_of(id))
    }

    pub fn parent_of(&self, id: Uuid) -> Option<Uuid> {
        each!(self, d => d.parent_of(id))
    }

    pub fn local_ids(&self) -> BTreeSet<Uuid> {
        each!(self, d => d.local_ids())
    }

    pub fn open_ids(&self) -> BTreeSet<Uuid> {
        each!(self, d => d.open_ids())
    }

    pub fn try_move_to(&mut self, id: Uuid, parent: Uuid, now: u64) -> bool {
        each!(self, d => d.try_move_to(id, parent, now))
    }

    pub fn toggle_pin(&mut self, id: Uuid, now: u64) {
        each!(self, d => d.toggle_pin(id, now))
    }

    pub fn misses_a_write_to(&self, id: Uuid) -> bool {
        each!(self, d => d.misses_a_write_to(id))
    }

    pub fn nodes(&self) -> BTreeMap<Uuid, Held> {
        each!(self, d => d.nodes())
    }
}

impl From<OldDevice> for Device {
    fn from(device: OldDevice) -> Self {
        Device::Old(device)
    }
}

impl From<NewDevice> for Device {
    fn from(device: NewDevice) -> Self {
        Device::New(device)
    }
}
