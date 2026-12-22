// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! The sync pass for documents that have moved to Loro: devices with a
//! profile store each and one shared folder, passing as the hosts do, with
//! one `FileCopies` per device for the session.

use std::collections::BTreeMap;

use loro::{
    Container, ContainerID, ContainerTrait, ContainerType, ExportMode, LoroDoc, ToJson,
    VersionVector,
};
use serde_json::Value;

use crate::crypto::Key;
use crate::loro_doc;
use crate::loro_file::{self, LoroFile};
use crate::store::{self, DeviceId, MemoryStore, StorageProvider};
use crate::sync::{FileCopies, SyncReport, Target, sync_remembering};
use crate::sync_loro::without_memos;
use crate::types::test_support::{base_doc, dev_a, dev_b, test_key, uid, ws_of};
use crate::types::{Document, NodeId, Timestamp};

const WS: &str = "workspaces";

/// A wall clock in 2027, the base every scenario's clocks are offset from.
const BASE: Timestamp = 1_800_000_000_000;
const SECOND: i128 = 1000;
const DAY: i128 = 24 * 60 * 60 * SECOND;
const YEAR: i128 = 365 * DAY;

fn dev_c() -> DeviceId {
    DeviceId::from_bytes([0xc; 16])
}

/// What each device's clock reads at each step of a scenario.
type Clock<'a> = &'a dyn Fn(usize, u64) -> Timestamp;
type OwnedClock = Box<dyn Fn(usize, u64) -> Timestamp>;

fn true_clock(_: usize, step: u64) -> Timestamp {
    BASE + step * 1000
}

/// One device: its profile store, its document as its host holds it, and the
/// `FileCopies` its host keeps for the session.
struct Device {
    id: DeviceId,
    index: usize,
    profile: MemoryStore,
    copies: FileCopies,
    doc: Document,
}

/// The folder every device shares, the key, and the scenario's clock.
struct World<'a> {
    key: Key,
    folder: MemoryStore,
    clock: Clock<'a>,
    step: u64,
    /// Time passed beyond what the clock reads, on every device and the
    /// server.
    later: Timestamp,
    /// Whether the hosts have a timer time to give the passes.
    server: bool,
    /// Peer files each device's listing of the folder leaves out, as
    /// `(device, peer)`.
    hidden: Vec<(DeviceId, DeviceId)>,
}

impl<'a> World<'a> {
    fn new(clock: Clock<'a>) -> Self {
        World {
            key: test_key(),
            folder: MemoryStore::new(),
            clock,
            step: 0,
            later: 0,
            server: true,
            hidden: Vec::new(),
        }
    }

    /// The timer time: the true time, whatever the devices'
    /// clocks read.
    fn timer_now(&self) -> Option<Timestamp> {
        self.server
            .then(|| true_clock(0, self.step).saturating_add(self.later))
    }

    fn now(&mut self, device: &Device) -> Timestamp {
        self.read(device.index)
    }

    fn read(&mut self, index: usize) -> Timestamp {
        self.step += 1;
        (self.clock)(index, self.step).saturating_add(self.later)
    }

    /// A device that has moved `doc` to Loro: a Loro document seeded from it
    /// under a peer of an earlier session, written as its `.loro` file in its
    /// profile and in the folder, the stub at its `.json` path in the
    /// folder, and a first profile pass of this session, as the migration's
    /// own passes would leave it.
    fn migrated(&mut self, id: DeviceId, index: usize, doc: &Document) -> Device {
        let profile = MemoryStore::new();
        let seeded = LoroDoc::new();
        seeded.set_peer_id(1000 + index as u64).unwrap();
        loro_doc::seed(&seeded, doc).unwrap();
        write_loro(&self.key, &profile, id, &seeded, Vec::new());
        write_loro(&self.key, &self.folder, id, &seeded, Vec::new());
        let json = store::device_path(&self.key, WS, id);
        self.folder
            .write(&json, &crate::crypto::stub(&self.key, &json).unwrap())
            .unwrap();
        let mut device = Device {
            id,
            index,
            profile,
            copies: FileCopies::with_peer(index as u64 + 1),
            doc: doc.clone(),
        };
        self.profile(&mut device);
        device
    }

    fn profile(&mut self, device: &mut Device) -> SyncReport {
        let now = self.now(device);
        device.copies.set_timer_now(self.timer_now());
        pass_on(&self.key, None, device, now)
    }

    fn shared(&mut self, device: &mut Device) -> SyncReport {
        let now = self.now(device);
        device.copies.set_timer_now(self.timer_now());
        let hidden: Vec<String> = self
            .hidden
            .iter()
            .filter(|(by, _)| *by == device.id)
            .map(|(_, peer)| store::loro_path(&self.key, WS, *peer))
            .collect();
        let folder = Hiding {
            files: &self.folder,
            hidden,
        };
        pass_through(&self.key, &folder, Target::Shared, device, now)
    }

    /// A host's whole pass: local, shared, local again.
    fn round(&mut self, device: &mut Device) {
        let reports = [
            self.profile(device),
            self.shared(device),
            self.profile(device),
        ];
        for report in reports {
            assert!(report.errors.is_empty(), "{:?}", report.errors);
        }
    }

    fn rounds(&mut self, devices: &mut [&mut Device], times: usize) {
        for _ in 0..times {
            for device in devices.iter_mut() {
                self.round(device);
            }
        }
    }

    fn add_tab(&mut self, device: &mut Device, n: u128) {
        let now = self.now(device);
        let ws = ws_of(&device.doc);
        device.doc.add_tab(
            ws,
            format!("T{n}"),
            format!("https://{n}.example/"),
            uid(n),
            device.id,
            now,
        );
    }

    fn rename(&mut self, device: &mut Device, id: NodeId, name: &str) {
        let now = self.now(device);
        device.doc.rename(id, name, device.id, now);
    }
}

/// A folder whose listing leaves out the paths in `hidden`, as a cloud
/// client's listing can while it syncs.
struct Hiding<'a> {
    files: &'a MemoryStore,
    hidden: Vec<String>,
}

impl StorageProvider for Hiding<'_> {
    fn list(&self, prefix: &str) -> Result<Vec<String>, crate::types::Error> {
        let mut listed = self.files.list(prefix)?;
        listed.retain(|path| !self.hidden.contains(path));
        Ok(listed)
    }

    fn read(&self, path: &str) -> Result<Vec<u8>, crate::types::Error> {
        self.files.read(path)
    }

    fn write(&self, path: &str, bytes: &[u8]) -> Result<(), crate::types::Error> {
        self.files.write(path, bytes)
    }
}

/// A pass of `device` on `folder`, or on its profile when that is `None`.
fn pass_on(
    key: &Key,
    folder: Option<&MemoryStore>,
    device: &mut Device,
    now: Timestamp,
) -> SyncReport {
    match folder {
        Some(folder) => pass_through(key, folder, Target::Shared, device, now),
        None => {
            let profile = std::mem::take(&mut device.profile);
            let report = pass_through(key, &profile, Target::Profile, device, now);
            device.profile = profile;
            report
        }
    }
}

fn pass_through<S: StorageProvider>(
    key: &Key,
    store: &S,
    target: Target,
    device: &mut Device,
    now: Timestamp,
) -> SyncReport {
    sync_remembering(
        store,
        key,
        device.id,
        WS,
        &mut device.doc,
        now,
        target,
        None,
        &mut device.copies,
    )
    .unwrap()
}

fn write_loro(
    key: &Key,
    store: &MemoryStore,
    device: DeviceId,
    loro: &LoroDoc,
    local: Vec<(NodeId, crate::types::Node)>,
) {
    let path = store::loro_path(key, WS, device);
    let file = LoroFile {
        snapshot: loro.export(ExportMode::Snapshot).unwrap(),
        local,
        vv: loro.oplog_vv(),
        seen: BTreeMap::new(),
        old_view: None,
    };
    store
        .write(&path, &loro_file::seal(key, &path, &file).unwrap())
        .unwrap();
}

fn read_loro(key: &Key, store: &MemoryStore, device: DeviceId) -> LoroFile {
    let path = store::loro_path(key, WS, device);
    loro_file::open(key, &path, &store.read(&path).unwrap()).unwrap()
}

/// Every file in `store`, by path.
fn files(store: &MemoryStore) -> BTreeMap<String, Vec<u8>> {
    store
        .list("")
        .unwrap()
        .into_iter()
        .map(|path| {
            let bytes = store.read(&path).unwrap();
            (path, bytes)
        })
        .collect()
}

/// `doc`'s shared state with every stamp blanked: the values a stamp holds
/// differ with the clock by design, and nothing else may.
fn unstamped(doc: &Document) -> String {
    fn blank(value: &mut Value) {
        match value {
            Value::Object(map) => {
                for (key, value) in map.iter_mut() {
                    if key.ends_with("_at")
                        || key.ends_with("_by")
                        || ["at", "by", "added"].contains(&key.as_str())
                    {
                        *value = Value::Null;
                    } else {
                        blank(value);
                    }
                }
            }
            Value::Array(items) => items.iter_mut().for_each(blank),
            _ => {}
        }
    }
    let mut value: Value = serde_json::from_str(&doc.shared_state_json().unwrap()).unwrap();
    blank(&mut value);
    value.to_string()
}

fn name(doc: &Document, id: NodeId) -> Option<&str> {
    doc.node(id).map(|node| node.content.name.as_str())
}

// The scenarios, each run under a clock. Each returns every device's
// document at its end.

fn three_devices(clock: Clock) -> Vec<Document> {
    let mut w = World::new(clock);
    let base = base_doc();
    let ws = ws_of(&base);
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    let mut c = w.migrated(dev_c(), 2, &base);
    w.add_tab(&mut a, 10);
    w.add_tab(&mut b, 11);
    w.rename(&mut c, ws, "Renamed on C");
    w.rounds(&mut [&mut a, &mut b, &mut c], 2);
    w.rename(&mut a, uid(11), "B's tab, renamed on A");
    c.doc.remove(uid(10));
    w.rounds(&mut [&mut c, &mut b, &mut a], 2);
    vec![a.doc, b.doc, c.doc]
}

fn close_against_edit(clock: Clock) -> Vec<Document> {
    let mut w = World::new(clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    w.add_tab(&mut a, 10);
    w.rounds(&mut [&mut a, &mut b], 1);
    assert!(b.doc.node(uid(10)).is_some());
    // B renames after A's close, by its clock, without having seen it.
    a.doc.remove(uid(10));
    w.round(&mut a);
    w.rename(&mut b, uid(10), "Edited on B");
    w.rounds(&mut [&mut b, &mut a], 3);
    vec![a.doc, b.doc]
}

fn offline_close(clock: Clock) -> Vec<Document> {
    let mut w = World::new(clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    let mut c = w.migrated(dev_c(), 2, &base);
    w.add_tab(&mut a, 10);
    w.rounds(&mut [&mut a, &mut b, &mut c], 1);
    // A loses the folder: it closes the tab, opens another, and passes on
    // its profile alone, while B and C keep editing the tab.
    a.doc.remove(uid(10));
    w.add_tab(&mut a, 12);
    for _ in 0..3 {
        w.profile(&mut a);
    }
    w.rename(&mut b, uid(10), "Edited on B");
    w.rounds(&mut [&mut b, &mut c], 2);
    w.rename(&mut c, uid(10), "Edited on C");
    w.rounds(&mut [&mut c, &mut b], 2);
    // The folder returns.
    w.rounds(&mut [&mut a, &mut b, &mut c], 2);
    vec![a.doc, b.doc, c.doc]
}

fn restored_profile(clock: Clock) -> Vec<Document> {
    let mut w = World::new(clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    w.add_tab(&mut a, 10);
    w.add_tab(&mut a, 11);
    w.rounds(&mut [&mut a, &mut b], 1);
    let backup = (files(&a.profile), a.doc.clone());
    // What A does after the backup, which reached the folder.
    w.add_tab(&mut a, 12);
    a.doc.remove(uid(11));
    w.rounds(&mut [&mut a, &mut b], 1);

    // A's profile comes back from the backup, with its host's document,
    // and a new session.
    let profile = MemoryStore::new();
    for (path, bytes) in backup.0 {
        profile.write(&path, &bytes).unwrap();
    }
    let mut restored = Device {
        id: dev_a(),
        index: 0,
        profile,
        copies: FileCopies::with_peer(99),
        doc: backup.1,
    };
    // It opens a tab before it reaches the folder, so its first operations
    // would reuse counters its earlier self published, under the same peer.
    w.add_tab(&mut restored, 13);
    w.profile(&mut restored);
    w.round(&mut restored);
    w.rename(&mut restored, uid(10), "Renamed after the restore");
    w.rounds(&mut [&mut restored, &mut b], 2);
    vec![restored.doc, b.doc]
}

/// A device with a local tab, two devices idle once they agree, and a
/// device whose own file in the folder is damaged.
fn local_idle_and_damaged(clock: Clock) -> Vec<Document> {
    let mut w = World::new(clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    w.add_tab(&mut a, 10);
    a.doc.node_mut(uid(10)).unwrap().content.local = true;
    w.add_tab(&mut a, 11);
    w.rounds(&mut [&mut a, &mut b], 2);
    let held = (files(&w.folder), files(&a.profile), files(&b.profile));
    w.rounds(&mut [&mut b, &mut a], 2);
    assert_eq!(
        (files(&w.folder), files(&a.profile), files(&b.profile)),
        held,
        "idle devices write nothing"
    );
    let path = store::loro_path(&w.key, WS, dev_b());
    w.folder.write(&path, b"damaged").unwrap();
    w.rename(&mut b, uid(11), "Renamed on B");
    w.profile(&mut b);
    assert!(w.shared(&mut b).refused_write);
    w.profile(&mut b);
    w.rename(&mut a, ws_of(&base), "Renamed on A");
    w.profile(&mut a);
    assert_eq!(w.shared(&mut a).errors[0].device, dev_b());
    w.profile(&mut b);
    w.shared(&mut b);
    assert_eq!(w.folder.read(&path).unwrap(), b"damaged");
    vec![a.doc, b.doc]
}

fn assert_converged(docs: &[Document]) {
    for doc in &docs[1..] {
        assert_eq!(
            doc.shared_state_json().unwrap(),
            docs[0].shared_state_json().unwrap()
        );
    }
}

#[test]
fn three_devices_converge() {
    let docs = three_devices(&true_clock);
    assert_converged(&docs);
    let doc = &docs[0];
    assert_eq!(name(doc, ws_of(doc)), Some("Renamed on C"));
    assert_eq!(name(doc, uid(11)), Some("B's tab, renamed on A"));
    assert!(doc.node(uid(10)).is_none());
}

#[test]
fn a_close_on_one_device_never_returns() {
    let docs = close_against_edit(&true_clock);
    assert_converged(&docs);
    for doc in &docs {
        assert!(doc.node(uid(10)).is_none(), "the close holds");
    }
}

#[test]
fn an_offline_close_holds_when_the_folder_returns() {
    let docs = offline_close(&true_clock);
    assert_converged(&docs);
    for doc in &docs {
        assert!(doc.node(uid(10)).is_none(), "the close holds");
        assert!(doc.node(uid(12)).is_some(), "the offline open arrives");
    }
}

#[test]
fn a_restored_profile_takes_a_new_peer_and_loses_nothing() {
    let docs = restored_profile(&true_clock);
    assert_converged(&docs);
    let doc = &docs[0];
    assert!(
        doc.node(uid(12)).is_some(),
        "an open after the backup stays"
    );
    assert!(
        doc.node(uid(11)).is_none(),
        "a close after the backup stays"
    );
    assert!(
        doc.node(uid(13)).is_some(),
        "an open after the restore arrives"
    );
    assert_eq!(name(doc, uid(10)), Some("Renamed after the restore"));
}

#[test]
fn an_idle_device_writes_nothing() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    w.add_tab(&mut a, 10);
    w.rounds(&mut [&mut a, &mut b], 2);
    let held = (files(&w.folder), files(&a.profile), files(&b.profile));
    w.rounds(&mut [&mut a, &mut b], 3);
    assert_eq!(
        (files(&w.folder), files(&a.profile), files(&b.profile)),
        held
    );

    // An edit on A rewrites A's files, and B's once B takes it.
    w.rename(&mut a, uid(10), "Renamed");
    w.round(&mut a);
    let folder = files(&w.folder);
    let a_path = store::loro_path(&w.key, WS, dev_a());
    let b_path = store::loro_path(&w.key, WS, dev_b());
    assert_ne!(folder[&a_path], held.0[&a_path]);
    assert_eq!(folder[&b_path], held.0[&b_path]);
    w.round(&mut b);
    assert_ne!(files(&w.folder)[&b_path], held.0[&b_path]);
    // A's file is trimmed to the edit once B's file shows B holds it.
    w.round(&mut a);
    let quiet = files(&w.folder);
    w.rounds(&mut [&mut a, &mut b], 2);
    assert_eq!(files(&w.folder), quiet);
}

#[test]
fn a_new_session_writes_nothing_while_nothing_changed() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    w.add_tab(&mut a, 10);
    w.round(&mut a);
    let held = (files(&w.folder), files(&a.profile));
    let mut again = Device {
        copies: FileCopies::with_peer(7),
        ..a
    };
    w.round(&mut again);
    assert_eq!((files(&w.folder), files(&again.profile)), held);
}

#[test]
fn local_nodes_never_reach_the_shared_file() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    w.add_tab(&mut a, 10);
    a.doc.node_mut(uid(10)).unwrap().content.local = true;
    w.add_tab(&mut a, 11);
    w.rounds(&mut [&mut a, &mut b], 2);

    assert!(b.doc.node(uid(10)).is_none());
    assert!(b.doc.node(uid(11)).is_some());
    let shared = read_loro(&w.key, &w.folder, dev_a());
    assert!(shared.local.is_empty());
    let loro = LoroDoc::new();
    loro.import(&shared.snapshot).unwrap();
    assert!(
        loro_doc::to_document(&loro)
            .unwrap()
            .node(uid(10))
            .is_none()
    );
    let profile = read_loro(&w.key, &a.profile, dev_a());
    assert_eq!(
        profile.local.iter().map(|(id, _)| *id).collect::<Vec<_>>(),
        [uid(10)]
    );
    assert!(a.doc.node(uid(10)).unwrap().content.local);

    // A new session whose host starts from nothing gets the local node back
    // from the profile.
    let mut fresh = Device {
        copies: FileCopies::with_peer(8),
        doc: Document::new(),
        ..a
    };
    w.profile(&mut fresh);
    assert!(fresh.doc.node(uid(10)).unwrap().content.local);
    assert!(fresh.doc.node(uid(11)).is_some());

    // A node the host makes local leaves the folder, and stays here.
    fresh.doc.node_mut(uid(11)).unwrap().content.local = true;
    w.round(&mut fresh);
    w.round(&mut b);
    assert!(b.doc.node(uid(11)).is_none());
    assert!(fresh.doc.node(uid(11)).unwrap().content.local);
}

#[test]
fn a_rename_of_a_local_tab_alone_reaches_the_profile_file() {
    let mut w = World::new(&true_clock);
    let mut a = w.migrated(dev_a(), 0, &base_doc());
    w.add_tab(&mut a, 10);
    a.doc.node_mut(uid(10)).unwrap().content.local = true;
    w.round(&mut a);
    w.round(&mut a);
    // Loro holds nothing of the tab, so its version does not move.
    w.rename(&mut a, uid(10), "Renamed here");
    w.profile(&mut a);
    let profile = read_loro(&w.key, &a.profile, dev_a());
    assert_eq!(profile.local[0].1.content.name, "Renamed here");
}

#[test]
fn a_local_mark_in_a_peers_file_is_dropped() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut marked = base.clone();
    let ws = ws_of(&marked);
    marked.add_tab(ws, "T", "https://t.example/", uid(10), dev_a(), 1);
    marked.node_mut(uid(10)).unwrap().content.local = true;
    w.migrated(dev_a(), 0, &marked);
    let mut b = w.migrated(dev_b(), 1, &base);
    w.round(&mut b);
    assert!(!b.doc.node(uid(10)).unwrap().content.local);
}

#[test]
fn a_damaged_own_loro_file_is_never_overwritten() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    w.rounds(&mut [&mut a, &mut b], 1);
    let path = store::loro_path(&w.key, WS, dev_a());
    let damaged = b"svl\x02 not a sealed file".to_vec();
    w.folder.write(&path, &damaged).unwrap();

    w.add_tab(&mut a, 10);
    w.add_tab(&mut b, 11);
    w.profile(&mut b);
    w.shared(&mut b);
    for _ in 0..2 {
        w.profile(&mut a);
        let report = w.shared(&mut a);
        assert!(report.refused_write);
        assert_eq!(report.errors.len(), 1);
        assert!(report.errors[0].own);
        assert_eq!(report.errors[0].device, dev_a());
    }
    assert_eq!(w.folder.read(&path).unwrap(), damaged);
    assert!(a.doc.node(uid(11)).is_some(), "A still takes B's changes");

    // A new session whose profile file is damaged leaves its document be.
    let profile_path = store::loro_path(&w.key, WS, dev_a());
    a.profile.write(&profile_path, &damaged).unwrap();
    let held = a.doc.clone();
    let mut fresh = Device {
        copies: FileCopies::with_peer(9),
        ..a
    };
    let report = w.profile(&mut fresh);
    assert!(report.refused_write);
    assert!(report.errors[0].own);
    assert_eq!(
        serde_json::to_string(&fresh.doc).unwrap(),
        serde_json::to_string(&held).unwrap()
    );
    assert_eq!(fresh.profile.read(&profile_path).unwrap(), damaged);
}

#[test]
fn an_own_file_that_opens_but_will_not_import_is_never_overwritten() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    w.round(&mut a);
    let path = store::loro_path(&w.key, WS, dev_a());
    let file = LoroFile {
        snapshot: b"not a loro export".to_vec(),
        local: Vec::new(),
        vv: loro::VersionVector::new(),
        seen: BTreeMap::new(),
        old_view: None,
    };
    let sealed = loro_file::seal(&w.key, &path, &file).unwrap();
    w.folder.write(&path, &sealed).unwrap();
    w.add_tab(&mut a, 10);
    for _ in 0..2 {
        let report = w.shared(&mut a);
        assert!(report.refused_write);
        assert!(report.errors[0].own);
    }
    assert_eq!(w.folder.read(&path).unwrap(), sealed);
}

#[test]
fn a_pass_reports_what_it_brought_and_its_peers() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    let _c = w.migrated(dev_c(), 2, &base);
    w.add_tab(&mut a, 10);
    w.add_tab(&mut a, 11);
    w.round(&mut a);
    w.round(&mut b);
    a.doc.remove(uid(11));
    w.rename(&mut a, uid(10), "Renamed");
    w.add_tab(&mut a, 12);
    w.round(&mut a);

    let report = w.shared(&mut b);
    assert_eq!(report.merged, 3, "A's file, C's and B's own");
    assert_eq!(report.changed, [uid(10), uid(12)]);
    assert_eq!(report.removed, [uid(11)]);
    assert!(report.harmed_by_clock.is_empty());
    let again = w.shared(&mut b);
    assert_eq!(again.merged, 3, "files already held still count");
    assert!(again.changed.is_empty() && again.removed.is_empty());

    // The host's own edits are no news to it.
    w.add_tab(&mut b, 13);
    let report = w.shared(&mut b);
    assert!(report.changed.is_empty() && report.removed.is_empty());
}

#[test]
fn a_pass_names_the_groups_it_brought_and_the_device_that_wrote_each() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    w.add_tab(&mut a, 10);
    w.round(&mut a);
    w.round(&mut b);
    w.rename(&mut a, uid(10), "Renamed");
    w.add_tab(&mut a, 12);
    w.round(&mut a);

    let report = w.shared(&mut b);
    assert_eq!(report.changed, [uid(10), uid(12)]);
    let groups = |at: usize| -> Vec<(&str, Option<DeviceId>)> {
        report.written[at].iter().map(|g| (g.group, g.by)).collect()
    };
    assert_eq!(
        groups(0),
        [("content", Some(dev_a()))],
        "a rename writes content alone"
    );
    assert_eq!(
        groups(1),
        [
            ("content", Some(dev_a())),
            ("placement", Some(dev_a())),
            ("lifecycle", Some(dev_a())),
            ("appearance", Some(dev_a())),
        ],
        "a new tab lists every group it carries"
    );
}

#[test]
fn a_bad_or_newer_peer_file_is_reported_and_the_rest_still_merge() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    let c = w.migrated(dev_c(), 2, &base);
    w.add_tab(&mut a, 10);
    w.round(&mut a);
    let c_path = store::loro_path(&w.key, WS, c.id);
    let mut newer = w.folder.read(&c_path).unwrap();
    newer[3] = 3;
    w.folder.write(&c_path, &newer).unwrap();
    let d = DeviceId::from_bytes([0xd; 16]);
    let d_path = store::loro_path(&w.key, WS, d);
    w.folder.write(&d_path, b"garbage").unwrap();

    let report = w.shared(&mut b);
    assert_eq!(report.merged, 2, "A's file and B's own, read anew");
    assert_eq!(report.schema_too_new.len(), 1);
    assert_eq!(report.schema_too_new[0].device, c.id);
    assert_eq!(report.errors.len(), 1);
    assert_eq!(report.errors[0].device, d);
    assert!(!report.errors[0].own);
    assert!(!report.refused_write);
    assert!(b.doc.node(uid(10)).is_some());
    // A file that failed is read again, and fails again.
    let again = w.shared(&mut b);
    assert_eq!((again.errors.len(), again.schema_too_new.len()), (1, 1));
}

#[test]
fn a_document_with_no_loro_file_syncs_as_before() {
    let w = World::new(&true_clock);
    let mut doc = base_doc();
    let mut copies = FileCopies::default();
    sync_remembering(
        &w.folder,
        &w.key,
        dev_a(),
        WS,
        &mut doc,
        BASE,
        Target::Shared,
        None,
        &mut copies,
    )
    .unwrap();
    assert!(copies.loro.is_none());
    assert!(
        w.folder
            .read(&store::device_path(&w.key, WS, dev_a()))
            .is_ok()
    );
    assert!(
        w.folder
            .read(&store::loro_path(&w.key, WS, dev_a()))
            .is_err()
    );
}

#[test]
fn an_archive_expiry_reaches_every_device() {
    use crate::archive::archive_idle;
    let key = test_key();
    let folder = MemoryStore::new();
    let mut tree = Document::new();
    tree.add_workspace("W", None, uid(1), dev_a(), 1);
    tree.add_tab(uid(1), "T", "https://t.example/", uid(10), dev_a(), 1);
    let mut archive = Document::new();
    let (seen, empty) = (
        BTreeMap::from([(uid(10), 1)]),
        std::collections::BTreeSet::new(),
    );
    let day = DAY as Timestamp;
    let sweep = crate::archive::Sweep {
        default: "7d",
        seen: &seen,
        at: 10 * day,
        exempt: &empty,
        groups_and_splits: false,
    };
    archive_idle(&mut tree, &mut archive, &sweep, dev_a(), 10 * day).unwrap();
    assert_eq!(archive.nodes.len(), 1);

    let mut devices: Vec<(DeviceId, MemoryStore, FileCopies, Document)> = [dev_a(), dev_b()]
        .into_iter()
        .enumerate()
        .map(|(i, id)| {
            let profile = MemoryStore::new();
            let seeded = LoroDoc::new();
            seeded.set_peer_id(500 + i as u64).unwrap();
            loro_doc::seed(&seeded, &archive).unwrap();
            let path = store::loro_path(&key, crate::types::ARCHIVE, id);
            for store in [&profile, &folder] {
                let file = LoroFile {
                    snapshot: seeded.export(ExportMode::Snapshot).unwrap(),
                    local: Vec::new(),
                    vv: seeded.oplog_vv(),
                    seen: BTreeMap::new(),
                    old_view: None,
                };
                store
                    .write(&path, &loro_file::seal(&key, &path, &file).unwrap())
                    .unwrap();
            }
            // The stub a moved device leaves in the folder.
            let json = store::device_path(&key, crate::types::ARCHIVE, id);
            folder
                .write(&json, &crate::crypto::stub(&key, &json).unwrap())
                .unwrap();
            (
                id,
                profile,
                FileCopies::with_peer(i as u64 + 1),
                archive.clone(),
            )
        })
        .collect();
    // Each device saw the entry when it was archived, and expires it 30
    // days after, as the host's sweep does before it asks for a pass.
    let entries_seen: BTreeMap<NodeId, Timestamp> =
        archive.nodes.keys().map(|id| (*id, 10 * day)).collect();
    let pass = |device: &mut (DeviceId, MemoryStore, FileCopies, Document),
                now: Timestamp,
                retention: Option<Timestamp>| {
        if let Some(retention) = retention {
            crate::archive::expire_seen(&mut device.3, retention, &entries_seen, now);
        }
        for (store, target) in [(&device.1, Target::Profile), (&folder, Target::Shared)] {
            sync_remembering(
                store,
                &key,
                device.0,
                crate::types::ARCHIVE,
                &mut device.3,
                now,
                target,
                None,
                &mut device.2,
            )
            .unwrap();
        }
    };
    let (a, b) = devices.split_at_mut(1);
    pass(&mut a[0], 20 * day, Some(30 * day));
    assert_eq!(a[0].3.nodes.len(), 1, "kept within the period");
    pass(&mut a[0], 41 * day, Some(30 * day));
    assert!(a[0].3.nodes.is_empty());
    pass(&mut b[0], 41 * day, None);
    assert!(b[0].3.nodes.is_empty(), "the expiry reached B");
    pass(&mut a[0], 42 * day, Some(30 * day));
    assert!(a[0].3.nodes.is_empty());
}

/// The clocks every scenario is replayed under: each offset, on one device
/// or all, set at the start or jumped to partway through, and devices set
/// years apart.
fn clocks() -> Vec<(String, OwnedClock)> {
    #[derive(Clone, Copy, Debug)]
    enum Reading {
        Offset(i128),
        Zero,
        Past2100,
    }
    fn read(reading: Reading, step: u64) -> Timestamp {
        match reading {
            Reading::Offset(offset) => {
                (i128::from(true_clock(0, step)) + offset).clamp(0, i128::from(u64::MAX)) as u64
            }
            Reading::Zero => 0,
            Reading::Past2100 => 4_200_000_000_000 + step * 1000,
        }
    }
    let mut readings = vec![Reading::Zero, Reading::Past2100];
    for offset in [SECOND, 4 * DAY, 3 * YEAR, 40 * YEAR] {
        readings.push(Reading::Offset(offset));
        readings.push(Reading::Offset(-offset));
    }
    let mut out: Vec<(String, OwnedClock)> = Vec::new();
    for reading in readings {
        for device in [Some(0), Some(1), Some(2), None] {
            out.push((
                format!("{reading:?} on {device:?}"),
                Box::new(move |dev, step| {
                    if device.is_none_or(|d| d == dev) {
                        read(reading, step)
                    } else {
                        true_clock(dev, step)
                    }
                }),
            ));
            out.push((
                format!("{reading:?} on {device:?} from step 12"),
                Box::new(move |dev, step| {
                    if step >= 12 && device.is_none_or(|d| d == dev) {
                        read(reading, step)
                    } else {
                        true_clock(dev, step)
                    }
                }),
            ));
            out.push((
                format!("{reading:?} on {device:?} until step 12"),
                Box::new(move |dev, step| {
                    if step < 12 && device.is_none_or(|d| d == dev) {
                        read(reading, step)
                    } else {
                        true_clock(dev, step)
                    }
                }),
            ));
        }
    }
    out.push((
        "devices decades apart".into(),
        Box::new(|dev, step| {
            let offset = [40 * YEAR, -40 * YEAR, 3 * YEAR][dev];
            read(Reading::Offset(offset), step)
        }),
    ));
    out.push((
        "every device jumping each step".into(),
        Box::new(|dev, step| {
            let offsets = [0, 40 * YEAR, -4 * DAY, -40 * YEAR, SECOND];
            read(
                Reading::Offset(offsets[(step as usize + dev) % offsets.len()]),
                step,
            )
        }),
    ));
    out
}

/// Replays `run` under every clock in [`clocks`], and asserts each device
/// ends with the document it ends with under the true clock, stamps aside.
fn assert_clock_invariant(run: fn(Clock) -> Vec<Document>) {
    let expected: Vec<String> = run(&true_clock).iter().map(unstamped).collect();
    for (clock, at) in clocks() {
        let got: Vec<String> = run(&*at).iter().map(unstamped).collect();
        assert_eq!(got, expected, "under {clock}");
    }
}

/// Runs `run` with the passes' exact memos and without, and asserts every
/// device ends with the same document, stamps included.
fn assert_memos_change_nothing(run: fn(Clock) -> Vec<Document>) {
    let with: Vec<String> = run(&true_clock)
        .iter()
        .map(|doc| doc.to_json().unwrap())
        .collect();
    let without: Vec<String> = without_memos(|| run(&true_clock))
        .iter()
        .map(|doc| doc.to_json().unwrap())
        .collect();
    assert_eq!(with, without);
}

/// One test per scenario, so they run in parallel.
mod outcome_is_identical_without_memos {
    use super::*;

    #[test]
    fn three_devices_converging() {
        assert_memos_change_nothing(three_devices);
    }

    #[test]
    fn a_close_against_an_edit() {
        assert_memos_change_nothing(close_against_edit);
    }

    #[test]
    fn an_offline_close() {
        assert_memos_change_nothing(offline_close);
    }

    #[test]
    fn a_restored_profile() {
        assert_memos_change_nothing(restored_profile);
    }

    #[test]
    fn local_idle_and_damaged_files() {
        assert_memos_change_nothing(local_idle_and_damaged);
    }

    #[test]
    fn a_quiet_device_returning() {
        assert_memos_change_nothing(quiet_device_returning);
    }

    #[test]
    fn trims_checked_on_every_round() {
        assert_memos_change_nothing(trims_checked);
    }
}

/// One test per scenario, so they run in parallel.
mod outcome_is_identical_under_every_clock {
    use super::*;

    #[test]
    fn three_devices_converging() {
        assert_clock_invariant(three_devices);
    }

    #[test]
    fn a_close_against_an_edit() {
        assert_clock_invariant(close_against_edit);
    }

    #[test]
    fn an_offline_close() {
        assert_clock_invariant(offline_close);
    }

    #[test]
    fn a_restored_profile() {
        assert_clock_invariant(restored_profile);
    }

    #[test]
    fn local_idle_and_damaged_files() {
        assert_clock_invariant(local_idle_and_damaged);
    }

    #[test]
    fn a_quiet_device_returning() {
        assert_clock_invariant(quiet_device_returning);
    }

    #[test]
    fn trims_checked_on_every_round() {
        assert_clock_invariant(trims_checked);
    }
}

#[test]
fn each_session_draws_its_own_peer_and_keeps_it() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let a = w.migrated(dev_a(), 0, &base);
    // Each session starts from the profile and document the last one left.
    let mut last = (files(&a.profile), a.doc.clone());
    let peers: Vec<u64> = (0..2)
        .map(|n| {
            let mut session = Device {
                id: a.id,
                index: 0,
                profile: MemoryStore::new(),
                copies: FileCopies::default(),
                doc: last.1.clone(),
            };
            for (path, bytes) in &last.0 {
                session.profile.write(path, bytes).unwrap();
            }
            w.profile(&mut session);
            let peer = session.copies.peer.unwrap();
            w.add_tab(&mut session, 10 + n);
            w.round(&mut session);
            assert_eq!(session.copies.peer, Some(peer));
            last = (files(&session.profile), session.doc.clone());
            peer
        })
        .collect();
    assert_ne!(peers[0], peers[1]);
}

#[test]
fn a_pinned_peer_is_the_one_its_edits_are_written_under() {
    let mut w = World::new(&true_clock);
    let mut a = w.migrated(dev_a(), 0, &base_doc());
    assert_eq!(a.copies.peer, Some(1));
    w.add_tab(&mut a, 10);
    w.profile(&mut a);
    let loro = LoroDoc::new();
    loro.import(&read_loro(&w.key, &a.profile, dev_a()).snapshot)
        .unwrap();
    assert!(loro.oplog_vv().get(&1).is_some_and(|counter| *counter > 0));
}

#[test]
fn a_closed_local_tab_stays_closed_when_an_older_own_file_returns() {
    let mut w = World::new(&true_clock);
    let mut a = w.migrated(dev_a(), 0, &base_doc());
    w.add_tab(&mut a, 10);
    a.doc.node_mut(uid(10)).unwrap().content.local = true;
    w.profile(&mut a);
    let older = files(&a.profile);
    a.doc.remove(uid(10));
    w.profile(&mut a);
    // A backup tool puts the profile's older file back while the host runs.
    for (path, bytes) in older {
        a.profile.write(&path, &bytes).unwrap();
    }
    w.profile(&mut a);
    assert!(a.doc.node(uid(10)).is_none());
}

/// What `device` has written to Loro in this session: its peer's counter.
fn own_ops(device: &Device) -> i32 {
    let peer = device.copies.peer.unwrap();
    device
        .copies
        .loro
        .as_ref()
        .unwrap()
        .vv()
        .get(&peer)
        .copied()
        .unwrap_or(0)
}

/// Device A replaces its document with a copy, closes a tab on the copy, and
/// passes with the copy, carrying its `FileCopies` across or starting a
/// fresh one.
fn close_on_a_copy(carry: bool) -> Vec<Document> {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    w.add_tab(&mut a, 10);
    w.rounds(&mut [&mut a, &mut b], 1);
    let mut copy = a.doc.clone();
    copy.remove(uid(10));
    a.doc = copy;
    if !carry {
        a.copies = FileCopies::with_peer(50);
    }
    w.rounds(&mut [&mut a, &mut b], 2);
    vec![a.doc, b.doc]
}

#[test]
fn a_close_on_a_copy_holds_whether_or_not_it_takes_the_sync_state() {
    for carry in [true, false] {
        let docs = close_on_a_copy(carry);
        assert_converged(&docs);
        for doc in &docs {
            assert!(doc.node(uid(10)).is_none(), "carry {carry}");
        }
    }
}

/// A host passes a copy, takes in a peer's changes, fails after the pass,
/// and keeps its older document beside the copy's sync state.
#[test]
fn an_older_document_handed_the_state_of_a_later_pass_undoes_nothing() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    w.add_tab(&mut a, 10);
    w.add_tab(&mut a, 11);
    w.rounds(&mut [&mut a, &mut b], 1);
    w.add_tab(&mut b, 12);
    w.rename(&mut b, uid(10), "Renamed on B");
    b.doc.remove(uid(11));
    w.round(&mut b);

    let older = a.doc.clone();
    w.shared(&mut a);
    assert!(a.doc.node(uid(12)).is_some());
    a.doc = older;
    let written = own_ops(&a);
    w.rounds(&mut [&mut a, &mut b], 2);
    assert_eq!(own_ops(&a), written, "A wrote nothing");
    let docs = [a.doc, b.doc];
    assert_converged(&docs);
    assert!(docs[0].node(uid(12)).is_some());
    assert!(docs[0].node(uid(11)).is_none());
    assert_eq!(name(&docs[0], uid(10)), Some("Renamed on B"));
}

#[test]
fn a_document_loaded_from_its_json_keeps_its_edits_and_a_peers_close() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    for n in 10..=12 {
        w.add_tab(&mut a, n);
    }
    w.rounds(&mut [&mut a, &mut b], 1);
    assert!(a.doc.loro_version.is_some());
    w.rename(&mut a, uid(10), "Renamed on A");
    a.doc.remove(uid(11));
    b.doc.remove(uid(12));
    w.round(&mut b);

    let json = a.doc.to_json().unwrap();
    let mut loaded = Device {
        doc: Document::from_json(&json).unwrap(),
        copies: FileCopies::with_peer(60),
        ..a
    };
    w.rounds(&mut [&mut loaded, &mut b], 2);
    let docs = [loaded.doc, b.doc];
    assert_converged(&docs);
    assert_eq!(name(&docs[0], uid(10)), Some("Renamed on A"));
    assert!(docs[0].node(uid(11)).is_none(), "A's close holds");
    assert!(docs[0].node(uid(12)).is_none(), "B's close holds");
}

#[test]
fn a_document_at_a_version_loro_lacks_carries_only_additions() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    for n in 10..=11 {
        w.add_tab(&mut a, n);
    }
    w.round(&mut a);
    for version in [vec!["999@424242".to_string()], vec!["not a version".into()]] {
        let mut doc = a.doc.clone();
        doc.loro_version = Some(version);
        doc.remove(uid(10));
        doc.rename(uid(11), "Renamed", dev_a(), BASE);
        let ws = ws_of(&doc);
        doc.add_tab(ws, "New", "https://new.example/", uid(12), dev_a(), BASE);
        let mut other = Device {
            doc,
            copies: FileCopies::with_peer(70),
            id: a.id,
            index: 0,
            profile: MemoryStore::new(),
        };
        for (path, bytes) in files(&a.profile) {
            other.profile.write(&path, &bytes).unwrap();
        }
        w.profile(&mut other);
        assert!(other.doc.node(uid(10)).is_some(), "a delete needs a base");
        assert_eq!(name(&other.doc, uid(11)), Some("T11"));
        assert!(other.doc.node(uid(12)).is_some());
    }
}

#[test]
fn the_old_format_drops_a_loro_version() {
    let w = World::new(&true_clock);
    let mut doc = base_doc();
    doc.loro_version = Some(vec!["1@2".into()]);
    sync_remembering(
        &w.folder,
        &w.key,
        dev_a(),
        WS,
        &mut doc,
        BASE,
        Target::Profile,
        None,
        &mut FileCopies::default(),
    )
    .unwrap();
    assert!(doc.loro_version.is_none());
    let path = store::device_path(&w.key, WS, dev_a());
    let json =
        crate::crypto::open(&w.key, path.as_bytes(), &w.folder.read(&path).unwrap()).unwrap();
    assert!(!String::from_utf8(json).unwrap().contains("loro_version"));
}

/// A folder that fails one listing or one write.
struct Failing<'a> {
    files: &'a MemoryStore,
    list: std::cell::Cell<bool>,
    write: std::cell::Cell<bool>,
}

impl StorageProvider for Failing<'_> {
    fn list(&self, prefix: &str) -> Result<Vec<String>, crate::types::Error> {
        if self.list.replace(false) {
            return Err(crate::types::Error::Io(std::io::Error::other("injected")));
        }
        self.files.list(prefix)
    }

    fn read(&self, path: &str) -> Result<Vec<u8>, crate::types::Error> {
        self.files.read(path)
    }

    fn write(&self, path: &str, bytes: &[u8]) -> Result<(), crate::types::Error> {
        if self.write.replace(false) {
            return Err(crate::types::Error::Io(std::io::Error::other("injected")));
        }
        self.files.write(path, bytes)
    }
}

#[test]
fn a_pass_that_fails_partway_never_writes_a_change_twice() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    w.add_tab(&mut a, 10);
    w.rounds(&mut [&mut a, &mut b], 1);

    for (list, write) in [(true, false), (false, true)] {
        // B edits, and A edits too, so the failing pass has a peer change
        // to take before the write.
        w.rename(&mut b, uid(10), if list { "B1" } else { "B2" });
        w.rename(&mut a, ws_of(&base), if list { "A1" } else { "A2" });
        w.round(&mut a);
        let now = w.now(&b);
        let failing = Failing {
            files: &w.folder,
            list: list.into(),
            write: write.into(),
        };
        assert!(
            sync_remembering(
                &failing,
                &w.key,
                b.id,
                WS,
                &mut b.doc,
                now,
                Target::Shared,
                None,
                &mut b.copies,
            )
            .is_err()
        );
        let written = own_ops(&b);
        w.shared(&mut b);
        w.round(&mut b);
        assert_eq!(own_ops(&b), written, "list {list}, write {write}");
        w.round(&mut a);
        assert_converged(&[a.doc.clone(), b.doc.clone()]);
    }
}

#[test]
fn a_repair_out_of_a_closed_group_is_written_once() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let ws = ws_of(&base);
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    let now = w.now(&a);
    a.doc.add_group(ws, "G", None, uid(20), dev_a(), now);
    w.rounds(&mut [&mut a, &mut b], 1);
    // A files a tab into the group while B closes the group, unseen.
    let now = w.now(&a);
    a.doc
        .add_tab(uid(20), "T", "https://t.example/", uid(21), dev_a(), now);
    b.doc.remove(uid(20));
    w.round(&mut a);
    // B repairs in the shared pass that reads A's change and writes the
    // place; A takes it, and neither writes anything of it after.
    w.profile(&mut b);
    assert!(!w.shared(&mut b).repaired.is_empty());
    w.profile(&mut b);
    let b_ops = own_ops(&b);
    w.round(&mut a);
    let a_ops = own_ops(&a);
    for doc in [&a.doc, &b.doc] {
        assert!(doc.node(uid(20)).is_none());
        assert_ne!(doc.node(uid(21)).unwrap().placement.parent, Some(uid(20)));
    }
    w.rounds(&mut [&mut a, &mut b], 2);
    assert_eq!((own_ops(&a), own_ops(&b)), (a_ops, b_ops));
}

/// A pass on `device`'s folder that fails at its peer listing.
fn failing_shared_pass(w: &mut World, device: &mut Device) {
    let now = w.now(device);
    let failing = Failing {
        files: &w.folder,
        list: true.into(),
        write: false.into(),
    };
    assert!(
        sync_remembering(
            &failing,
            &w.key,
            device.id,
            WS,
            &mut device.doc,
            now,
            Target::Shared,
            None,
            &mut device.copies,
        )
        .is_err()
    );
}

#[test]
fn edits_from_a_pass_that_failed_hold_against_an_older_copy() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    w.add_tab(&mut a, 10);
    w.add_tab(&mut a, 11);
    w.rounds(&mut [&mut a, &mut b], 1);
    let older = a.doc.clone();
    w.rename(&mut a, uid(10), "Renamed on A");
    a.doc.remove(uid(11));
    failing_shared_pass(&mut w, &mut a);
    assert_eq!(a.doc.loro_version, older.loro_version);

    // A copy from before the edits, at the same version, undoes neither.
    a.doc = older;
    w.rounds(&mut [&mut a, &mut b], 2);
    let docs = [a.doc, b.doc];
    assert_converged(&docs);
    assert_eq!(name(&docs[0], uid(10)), Some("Renamed on A"));
    assert!(docs[0].node(uid(11)).is_none());
}

#[test]
fn edits_from_a_pass_that_failed_are_not_written_twice() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    // Clearing the closed tab's map is an edit of its own, which this test
    // does not count.
    a.copies.loro.as_mut().unwrap().keeps_closed_values = true;
    w.add_tab(&mut a, 10);
    w.add_tab(&mut a, 11);
    w.round(&mut a);
    w.rename(&mut a, uid(10), "Renamed on A");
    a.doc.remove(uid(11));
    failing_shared_pass(&mut w, &mut a);
    let written = own_ops(&a);
    w.round(&mut a);
    assert_eq!(own_ops(&a), written);
    assert_eq!(name(&a.doc, uid(10)), Some("Renamed on A"));
    assert!(a.doc.node(uid(11)).is_none());
}

#[test]
fn a_rebuilt_base_takes_a_repaired_place_and_writes_no_edit() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let ws = ws_of(&base);
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    let now = w.now(&a);
    a.doc.add_tab(
        ws,
        "Before",
        "https://before.example/",
        uid(19),
        dev_a(),
        now,
    );
    a.doc.add_group(ws, "G", None, uid(20), dev_a(), now + 1);
    a.doc.add_tab(
        ws,
        "After",
        "https://after.example/",
        uid(22),
        dev_a(),
        now + 2,
    );
    w.rounds(&mut [&mut a, &mut b], 1);
    // B closes the group while A files a tab into it, unseen.
    let now = w.now(&a);
    a.doc
        .add_tab(uid(20), "N", "https://n.example/", uid(21), dev_a(), now);
    b.doc.remove(uid(20));
    w.round(&mut b);
    w.profile(&mut a);
    assert!(w.shared(&mut a).repaired.contains(&uid(21)));

    // A swap that failed left the state with a dropped copy: the next pass
    // reads the document's version back from history, knowing no place for
    // the closed group.
    let mut fresh = Device {
        copies: FileCopies::with_peer(80),
        ..a
    };
    w.shared(&mut fresh);
    assert_eq!(own_ops(&fresh), 0, "no edit written");
}

#[test]
fn an_export_loaded_again_has_no_base() {
    let mut w = World::new(&true_clock);
    let mut a = w.migrated(dev_a(), 0, &base_doc());
    w.add_tab(&mut a, 10);
    w.round(&mut a);
    assert!(a.doc.loro_version.is_some());
    let exported = crate::sync::export_json(&a.doc).unwrap();
    assert!(!exported.contains("loro_version"));
    let mut loaded = Document::from_json(&exported).unwrap();
    assert!(loaded.loro_version.is_none());
    loaded.remove(uid(10));
    a.doc = loaded;
    w.round(&mut a);
    assert!(
        a.doc.node(uid(10)).is_some(),
        "an export carries additions only"
    );
}

#[test]
fn a_tab_filed_in_a_closed_group_moves_once_to_its_place_and_stays() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let ws = ws_of(&base);
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    let mut c = w.migrated(dev_c(), 2, &base);
    let now = w.now(&a);
    a.doc.add_tab(
        ws,
        "Before",
        "https://before.example/",
        uid(19),
        dev_a(),
        now,
    );
    a.doc.add_group(ws, "G", None, uid(20), dev_a(), now + 1);
    a.doc.add_tab(
        ws,
        "After",
        "https://after.example/",
        uid(22),
        dev_a(),
        now + 2,
    );
    w.rounds(&mut [&mut a, &mut b], 1);
    // B closes the group while A files a tab into it, unseen.
    let now = w.now(&a);
    a.doc
        .add_tab(uid(20), "N", "https://n.example/", uid(21), dev_a(), now);
    b.doc.remove(uid(20));
    w.round(&mut a);
    w.round(&mut b);

    let placement = |doc: &Document| doc.node(uid(21)).unwrap().placement.clone();
    let mut places = Vec::new();
    let written = own_ops(&a);
    for _ in 0..3 {
        w.round(&mut a);
        places.push(placement(&a.doc));
    }
    assert_eq!(own_ops(&a), written, "no op written");
    let mut restarted = Device {
        copies: FileCopies::with_peer(90),
        ..a
    };
    w.round(&mut restarted);
    places.push(placement(&restarted.doc));
    assert_eq!(own_ops(&restarted), 0, "no op written after the restart");
    // C never held the group, and files the tab alike.
    w.rounds(&mut [&mut b, &mut c], 1);
    places.push(placement(&b.doc));
    places.push(placement(&c.doc));

    assert!(
        places.iter().all(|place| *place == places[0]),
        "{places:#?}"
    );
    assert_eq!(places[0].parent, Some(ws));
    let order = |id| restarted.doc.node(uid(id)).unwrap().placement.order.clone();
    assert!(order(19) < places[0].order && places[0].order < order(22));
    assert!(written > 0);
}

#[test]
fn a_move_out_of_a_closed_groups_place_after_a_restart_holds() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let ws = ws_of(&base);
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    let now = w.now(&a);
    a.doc.add_tab(
        ws,
        "Before",
        "https://before.example/",
        uid(19),
        dev_a(),
        now,
    );
    a.doc.add_group(ws, "G", None, uid(20), dev_a(), now + 1);
    a.doc.add_tab(
        ws,
        "After",
        "https://after.example/",
        uid(22),
        dev_a(),
        now + 2,
    );
    w.rounds(&mut [&mut a, &mut b], 1);
    let now = w.now(&a);
    a.doc
        .add_tab(uid(20), "N", "https://n.example/", uid(21), dev_a(), now);
    b.doc.remove(uid(20));
    w.round(&mut a);
    w.round(&mut b);
    w.round(&mut a);

    // A restarts, and the user moves N to the end before its first pass.
    let mut restarted = Device {
        copies: FileCopies::with_peer(91),
        ..a
    };
    let now = w.now(&restarted);
    crate::tree::move_node(
        &mut restarted.doc,
        uid(21),
        ws,
        Some(uid(22)),
        None,
        dev_a(),
        now,
    )
    .unwrap();
    let moved = restarted.doc.node(uid(21)).unwrap().placement.clone();
    w.rounds(&mut [&mut restarted, &mut b], 2);
    for doc in [&restarted.doc, &b.doc] {
        assert_eq!(doc.node(uid(21)).unwrap().placement, moved);
    }
}

// Trimming and rebasing.

const DAY_MS: Timestamp = DAY as Timestamp;

/// Whether the export `snapshot` keeps `needle` anywhere a reader of it can
/// reach: its state at the version it was trimmed at, any operation since,
/// its current state, or the map Loro keeps of each node in `closed`.
fn keeps(snapshot: &[u8], needle: &str, closed: &[NodeId]) -> bool {
    let loro = LoroDoc::new();
    loro.import(snapshot).unwrap();
    let root = loro.shallow_since_frontiers();
    let at_root = loro.fork();
    at_root.checkout(&root).unwrap();
    let start = loro.frontiers_to_vv(&root).unwrap();
    let ops = loro.export_json_updates(&start, &loro.oplog_vv()).unwrap();
    let mut texts = vec![
        loro.get_deep_value().to_json_value().to_string(),
        at_root.get_deep_value().to_json_value().to_string(),
        serde_json::to_string(&ops).unwrap(),
    ];
    let nodes = loro.get_map("nodes").id();
    for id in closed {
        let cid = ContainerID::new_mergeable(&nodes, &id.to_string(), ContainerType::Map);
        if let Some(Container::Map(map)) = loro.get_container(cid) {
            texts.push(map.get_deep_value().to_json_value().to_string());
        }
    }
    texts.iter().any(|text| text.contains(needle))
}

/// The operation ids the export `snapshot` was trimmed at.
fn root_of(snapshot: &[u8]) -> loro::Frontiers {
    LoroDoc::decode_import_blob_meta(snapshot, false)
        .unwrap()
        .start_frontiers
}

fn loro_of(device: &Device) -> &LoroDoc {
    device.copies.loro.as_ref().unwrap().doc()
}

#[test]
fn a_trim_removes_a_closed_tab_from_history() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    w.add_tab(&mut a, 10);
    w.rounds(&mut [&mut a, &mut b], 1);
    let url = "https://10.example/";
    assert!(keeps(
        &read_loro(&w.key, &w.folder, dev_b()).snapshot,
        url,
        &[]
    ));

    a.doc.remove(uid(10));
    w.rounds(&mut [&mut a, &mut b], 2);
    for (store, device) in [
        (&w.folder, dev_a()),
        (&w.folder, dev_b()),
        (&a.profile, dev_a()),
        (&b.profile, dev_b()),
    ] {
        let file = read_loro(&w.key, store, device);
        assert!(!root_of(&file.snapshot).is_empty(), "the file is trimmed");
        assert!(!keeps(&file.snapshot, url, &[uid(10)]), "{device:?}");
    }
    let untrimmed = loro_of(&a).export(ExportMode::Snapshot).unwrap();
    assert!(
        keeps(&untrimmed, url, &[uid(10)]),
        "the check finds the address in history"
    );
}

/// The address B sends tab 10 to while A closes it, unseen.
const CROSSED: &str = "https://crossed.example/secret";

/// A closes tab 10 while B, which has not seen the close, sends it to
/// [`CROSSED`]. Then both pass until each holds the other's changes and
/// has trimmed. With `clear` false, no pass clears a closed node's map.
fn crossed_edit(clear: bool) -> (World<'static>, Device, Device) {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    for device in [&mut a, &mut b] {
        device.copies.loro.as_mut().unwrap().keeps_closed_values = !clear;
    }
    w.add_tab(&mut a, 10);
    w.rounds(&mut [&mut a, &mut b], 1);
    // Loro settles a value two devices set at once by Lamport order, so B
    // makes edits A has not seen first, and its address outranks the close.
    for n in 11..14 {
        w.add_tab(&mut b, n);
    }
    w.profile(&mut b);
    a.doc.remove(uid(10));
    let now = w.now(&b);
    b.doc.set_content(
        uid(10),
        "T10",
        Some(CROSSED.to_string()),
        None,
        None,
        false,
        dev_b(),
        now,
    );
    w.round(&mut a);
    w.round(&mut b);
    w.rounds(&mut [&mut a, &mut b], 2);
    // Loro trims only at a version every operation it keeps comes before or
    // after, so an edit made once both hold everything moves the trim.
    let ws = ws_of(&a.doc);
    w.rename(&mut a, ws, "Renamed after the close");
    w.rounds(&mut [&mut a, &mut b], 4);
    (w, a, b)
}

/// Whether the export `snapshot`, opened on a device of its own, holds the
/// map Loro keeps of node `id` with any value in it.
fn holds_values_of(snapshot: &[u8], id: NodeId) -> bool {
    let loro = LoroDoc::new();
    loro.import(snapshot).unwrap();
    let nodes = loro.get_map("nodes").id();
    let cid = ContainerID::new_mergeable(&nodes, &id.to_string(), ContainerType::Map);
    match loro.get_container(cid) {
        Some(Container::Map(map)) => !map.is_empty(),
        _ => false,
    }
}

#[test]
fn a_crossed_edit_leaves_nothing_after_a_trim() {
    let (w, a, b) = crossed_edit(true);
    for doc in [&a.doc, &b.doc] {
        assert!(doc.node(uid(10)).is_none(), "the close holds");
    }
    for (store, device) in [
        (&w.folder, dev_a()),
        (&w.folder, dev_b()),
        (&a.profile, dev_a()),
        (&b.profile, dev_b()),
    ] {
        let file = read_loro(&w.key, store, device);
        assert!(!root_of(&file.snapshot).is_empty(), "the file is trimmed");
        assert!(!keeps(&file.snapshot, CROSSED, &[uid(10)]), "{device:?}");
        assert!(!holds_values_of(&file.snapshot, uid(10)), "{device:?}");
    }
}

#[test]
fn without_the_clear_a_crossed_edit_survives_every_trim() {
    let (w, _, _) = crossed_edit(false);
    let file = read_loro(&w.key, &w.folder, dev_a());
    assert!(!root_of(&file.snapshot).is_empty(), "the file is trimmed");
    assert!(keeps(&file.snapshot, CROSSED, &[uid(10)]));
    assert!(holds_values_of(&file.snapshot, uid(10)));
}

#[test]
fn once_the_closed_maps_are_clear_an_idle_device_writes_nothing() {
    let (mut w, mut a, mut b) = crossed_edit(true);
    let held = (files(&w.folder), files(&a.profile), files(&b.profile));
    let ops = (own_ops(&a), own_ops(&b));
    w.rounds(&mut [&mut a, &mut b], 3);
    assert_eq!(
        (files(&w.folder), files(&a.profile), files(&b.profile)),
        held
    );
    assert_eq!((own_ops(&a), own_ops(&b)), ops);
}

#[test]
fn a_tab_restored_after_its_map_was_cleared_opens_whole_everywhere() {
    let (mut w, mut a, mut b) = crossed_edit(true);
    let ws = ws_of(&a.doc);
    let now = w.now(&b);
    b.doc.add_tab(
        ws,
        "Restored",
        "https://restored.example/",
        uid(10),
        dev_b(),
        now,
    );
    w.rounds(&mut [&mut b, &mut a], 2);
    for doc in [&a.doc, &b.doc] {
        let node = doc.node(uid(10)).expect("the restore holds");
        assert_eq!(node.content.name, "Restored");
        assert_eq!(
            node.content.url.as_deref(),
            Some("https://restored.example/")
        );
    }
    assert_converged(&[a.doc, b.doc]);
}

/// A device that closes a node holds its map until every device it knows
/// has shown it holds the close: until then a device may still file a
/// node under it, unseen.
#[test]
fn a_closed_map_stays_until_every_device_holds_the_close() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    // A alone clears, and learns that B holds the close from B's file,
    // with no operation of B's to import.
    b.copies.loro.as_mut().unwrap().keeps_closed_values = true;
    w.add_tab(&mut a, 10);
    w.rounds(&mut [&mut a, &mut b], 1);
    a.doc.remove(uid(10));
    w.round(&mut a);
    w.round(&mut a);
    let file = read_loro(&w.key, &w.folder, dev_a());
    assert!(
        holds_values_of(&file.snapshot, uid(10)),
        "B lacks the close"
    );
    // The pass that reads B's file showing the close clears the map.
    w.round(&mut b);
    w.round(&mut a);
    let file = read_loro(&w.key, &w.folder, dev_a());
    assert!(!holds_values_of(&file.snapshot, uid(10)));
}

#[test]
fn a_device_with_no_shared_folder_clears_a_closed_map_at_once() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    a.copies.set_shared_folder(false);
    w.add_tab(&mut a, 10);
    w.profile(&mut a);
    a.doc.remove(uid(10));
    w.profile(&mut a);
    w.profile(&mut a);
    let file = read_loro(&w.key, &a.profile, dev_a());
    assert!(!holds_values_of(&file.snapshot, uid(10)));
}

/// A renames group 20 and files tab 21 in it while B closes it, unseen.
/// Every device shows tab 21 where the group stood, pass after pass, and
/// writes that place into Loro, so nothing is filed under the group and a
/// trim drops its map, the rename with it.
#[test]
fn a_crossed_rename_of_a_closed_group_holding_a_tab_leaves_no_file() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let ws = ws_of(&base);
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    let mut c = w.migrated(dev_c(), 2, &base);
    let now = w.now(&a);
    a.doc.add_tab(
        ws,
        "Before",
        "https://before.example/",
        uid(19),
        dev_a(),
        now,
    );
    a.doc.add_group(ws, "G", None, uid(20), dev_a(), now + 1);
    a.doc.add_tab(
        ws,
        "After",
        "https://after.example/",
        uid(22),
        dev_a(),
        now + 2,
    );
    w.rounds(&mut [&mut a, &mut b, &mut c], 1);
    // A's edits B has not seen outrank B's close by Lamport order, so the
    // rename lands in the closed group's map.
    for n in 30..33 {
        w.add_tab(&mut a, n);
    }
    w.profile(&mut a);
    let now = w.now(&a);
    a.doc.rename(uid(20), "Group of secrets", dev_a(), now);
    a.doc
        .add_tab(uid(20), "N", "https://n.example/", uid(21), dev_a(), now);
    b.doc.remove(uid(20));
    w.round(&mut a);
    w.round(&mut b);

    let placement = |doc: &Document| doc.node(uid(21)).unwrap().placement.clone();
    let mut places = Vec::new();
    for _ in 0..3 {
        w.rounds(&mut [&mut a, &mut b, &mut c], 1);
        places.extend([&a, &b, &c].map(|device| placement(&device.doc)));
    }
    w.rename(&mut c, uid(19), "Renamed after the close");
    for _ in 0..4 {
        w.rounds(&mut [&mut c, &mut a, &mut b], 1);
        places.extend([&a, &b, &c].map(|device| placement(&device.doc)));
    }
    assert!(
        places.iter().all(|place| *place == places[0]),
        "{places:#?}"
    );
    assert_eq!(places[0].parent, Some(ws));
    let order = |id| a.doc.node(uid(id)).unwrap().placement.order.clone();
    assert!(order(19) < places[0].order && places[0].order < order(22));
    for (store, device) in [
        (&w.folder, dev_a()),
        (&w.folder, dev_b()),
        (&w.folder, dev_c()),
        (&a.profile, dev_a()),
        (&b.profile, dev_b()),
        (&c.profile, dev_c()),
    ] {
        let file = read_loro(&w.key, store, device);
        assert!(!root_of(&file.snapshot).is_empty(), "the file is trimmed");
        assert!(!holds_values_of(&file.snapshot, uid(20)), "{device:?}");
        assert!(!keeps(&file.snapshot, "Group of secrets", &[uid(20)]));
    }
}

/// B restores tab 10 under its own id while A, unseen, clears the map Loro
/// keeps of it. A's clear outranks the restore by Lamport order, so it
/// removes keys the restore wrote; B, which holds the tab, writes them
/// again, and the tab ends whole on every device.
#[test]
fn a_restore_crossed_with_a_clear_ends_whole_everywhere() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let ws = ws_of(&base);
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    let mut c = w.migrated(dev_c(), 2, &base);
    w.add_tab(&mut a, 10);
    w.rounds(&mut [&mut a, &mut b, &mut c], 1);
    a.doc.remove(uid(10));
    w.rounds(&mut [&mut a, &mut b, &mut c], 1);
    // B restores before it sees the clear, which A makes after edits B has
    // not seen.
    let now = w.now(&b);
    b.doc.add_tab(
        ws,
        "Restored",
        "https://restored.example/",
        uid(10),
        dev_b(),
        now,
    );
    w.profile(&mut b);
    for n in 30..36 {
        w.add_tab(&mut a, n);
    }
    w.profile(&mut a);
    w.round(&mut a);
    let file = read_loro(&w.key, &w.folder, dev_a());
    assert!(!holds_values_of(&file.snapshot, uid(10)), "A cleared it");
    w.rounds(&mut [&mut b, &mut c, &mut a], 3);
    for doc in [&a.doc, &b.doc, &c.doc] {
        let node = doc.node(uid(10)).expect("the restore holds");
        assert_eq!(node.content.name, "Restored");
        assert_eq!(node.placement.parent, Some(ws));
    }
    assert_converged(&[a.doc, b.doc, c.doc]);
}

#[test]
fn files_trimmed_at_different_versions_import_either_way() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    w.rounds(&mut [&mut a, &mut b], 2);
    // Loro trims only at a version every operation it keeps comes before or
    // after: here, each edit made once both devices hold everything.
    w.add_tab(&mut a, 10);
    w.round(&mut a);
    w.round(&mut b);
    // A's file is trimmed before its next edits, B's, written once B holds
    // them, after.
    w.add_tab(&mut a, 11);
    w.rename(&mut a, uid(10), "Renamed on A");
    w.round(&mut a);
    w.round(&mut b);
    w.add_tab(&mut b, 12);
    w.round(&mut b);
    let file_a = read_loro(&w.key, &w.folder, dev_a()).snapshot;
    let file_b = read_loro(&w.key, &w.folder, dev_b()).snapshot;
    assert_ne!(root_of(&file_a), root_of(&file_b));

    let open = |files: &[&[u8]]| {
        let loro = LoroDoc::new();
        for file in files {
            loro.import(file).unwrap();
        }
        loro_doc::to_document(&loro).unwrap()
    };
    let docs = [
        open(&[&file_a, &file_b]),
        open(&[&file_b, &file_a]),
        open(&[&file_a]),
    ];
    assert_converged(&docs[..2]);
    for id in [10, 11, 12] {
        assert!(docs[0].node(uid(id)).is_some(), "{id}");
    }
    assert_eq!(name(&docs[0], uid(10)), Some("Renamed on A"));

    // Each device, started again from its own file, takes the other's.
    for device in [&mut a, &mut b] {
        device.copies = FileCopies::with_peer(device.index as u64 + 40);
    }
    w.rounds(&mut [&mut a, &mut b], 2);
    assert_converged(&[a.doc.clone(), b.doc.clone(), docs[0].clone()]);
    for device in [&a, &b] {
        assert_eq!(own_ops(device), 0, "neither device rebased");
    }
    assert_eq!(docs[2].nodes.len(), docs[0].nodes.len() - 1);
}

/// What [`quiet_device_returns`] saw on the way.
struct QuietRun {
    docs: Vec<Document>,
    /// Whether A's and B's files were trimmed past what C held while away.
    trimmed_past_c: bool,
    /// C's peer before it returned, and after.
    c_peers: (u64, u64),
}

/// C leaves the folder for 40 days while A closes a tab and B opens one.
/// Away, C opens a tab, renames one and closes another, then returns.
fn quiet_device_returns(clock: Clock) -> QuietRun {
    let mut w = World::new(clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    let mut c = w.migrated(dev_c(), 2, &base);
    for n in [10, 13, 14] {
        w.add_tab(&mut a, n);
    }
    w.rounds(&mut [&mut a, &mut b, &mut c], 2);

    w.later = 40 * DAY_MS;
    a.doc.remove(uid(10));
    w.add_tab(&mut b, 11);
    w.rounds(&mut [&mut a, &mut b], 1);
    // Loro trims only at a version every kept operation is before or after:
    // an edit made once both hold each other's.
    w.add_tab(&mut b, 15);
    w.rounds(&mut [&mut b, &mut a], 2);
    let held = loro_of(&c).oplog_vv();
    let trimmed_past_c = [dev_a(), dev_b()].iter().all(|device| {
        let file = read_loro(&w.key, &w.folder, *device);
        !root_of(&file.snapshot)
            .iter()
            .all(|id| held.includes_id(id))
    });

    w.add_tab(&mut c, 12);
    w.rename(&mut c, uid(13), "Renamed on C while away");
    c.doc.remove(uid(14));
    w.profile(&mut c);
    w.profile(&mut c);
    let before = c.copies.peer.unwrap();
    w.rounds(&mut [&mut c, &mut a, &mut b], 3);
    let after = c.copies.peer.unwrap();
    QuietRun {
        docs: vec![a.doc, b.doc, c.doc],
        trimmed_past_c,
        c_peers: (before, after),
    }
}

fn quiet_device_returning(clock: Clock) -> Vec<Document> {
    quiet_device_returns(clock).docs
}

#[test]
fn a_quiet_device_stops_holding_the_trim_and_rebases() {
    let run = quiet_device_returns(&true_clock);
    assert!(run.trimmed_past_c, "A and B trim past the quiet device");
    assert_ne!(run.c_peers.0, run.c_peers.1, "C rebased under a new peer");
    assert_converged(&run.docs);
}

#[test]
fn a_rebased_device_keeps_its_opens_edits_and_closes() {
    let run = quiet_device_returns(&true_clock);
    assert_converged(&run.docs);
    for doc in &run.docs {
        assert!(doc.node(uid(12)).is_some(), "C's open while away");
        assert_eq!(name(doc, uid(13)), Some("Renamed on C while away"));
        assert!(doc.node(uid(14)).is_none(), "C's close while away");
        assert!(doc.node(uid(11)).is_some(), "B's open while C was away");
        assert!(doc.node(uid(10)).is_none(), "A's close while C was away");
    }
}

#[test]
fn a_device_that_never_left_holds_the_trim_back() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    let mut c = w.migrated(dev_c(), 2, &base);
    w.rounds(&mut [&mut a, &mut b, &mut c], 1);
    // C's file last changed 29 days ago, by timer time.
    w.later = 29 * DAY_MS;
    w.add_tab(&mut a, 10);
    w.rounds(&mut [&mut a, &mut b], 3);
    let held = loro_of(&c).oplog_vv();
    for device in [dev_a(), dev_b()] {
        let file = read_loro(&w.key, &w.folder, device);
        assert!(
            root_of(&file.snapshot)
                .iter()
                .all(|id| held.includes_id(id))
        );
    }
    let peer = c.copies.peer;
    w.round(&mut c);
    assert_eq!(c.copies.peer, peer, "C imports without rebasing");
    assert!(c.doc.node(uid(10)).is_some());
}

#[test]
fn trim_point_takes_only_peers_that_are_not_quiet() {
    let own = VersionVector::from_iter([(1, 9), (2, 9), (3, 9)]);
    let at = |days: Timestamp| Some(BASE + days * DAY_MS);
    let peers = [
        (VersionVector::from_iter([(1, 5), (2, 9), (3, 9)]), at(31)),
        (VersionVector::from_iter([(1, 9), (2, 4), (3, 9)]), at(1)),
        (VersionVector::from_iter([(1, 9), (2, 9), (3, 1)]), None),
    ];
    let trim = |peers: &[(VersionVector, Option<Timestamp>)], now| {
        crate::sync_loro::trim_point(&own, peers, now)
    };
    // 30 days after its file last changed, the second peer is quiet. The
    // third, never timed, never is.
    assert_eq!(
        trim(&peers, at(31)),
        VersionVector::from_iter([(1, 5), (2, 9), (3, 1)])
    );
    assert_eq!(
        trim(&peers, Some(BASE + 31 * DAY_MS - 1)),
        VersionVector::from_iter([(1, 5), (2, 4), (3, 1)])
    );
    // 90 days on, a peer stops bounding this device's own changes too, and
    // with every peer gone nothing does.
    let lone = |now| {
        crate::sync_loro::trim_point(
            &VersionVector::from_iter([(1, 9), (4, 3)]),
            &[(VersionVector::from_iter([(1, 9)]), at(0))],
            now,
        )
    };
    assert_eq!(lone(at(89)), VersionVector::from_iter([(1, 9)]));
    assert_eq!(lone(at(90)), VersionVector::from_iter([(1, 9), (4, 3)]));
    assert_eq!(
        crate::sync_loro::trim_point(
            &VersionVector::from_iter([(1, 9), (4, 3), (5, 2)]),
            &[
                (VersionVector::from_iter([(1, 9)]), at(0)),
                (VersionVector::from_iter([(1, 9), (5, 2)]), at(89)),
            ],
            at(90)
        ),
        VersionVector::from_iter([(1, 9), (5, 2)]),
        "a peer not yet gone still bounds this device's own changes"
    );
    // With no timer time, nobody is quiet.
    assert_eq!(
        trim(&peers, None),
        VersionVector::from_iter([(1, 5), (2, 4), (3, 1)])
    );
    // A peer that is quiet still bounds this device's own changes: nothing
    // no peer was seen to hold is trimmed, and with no peers, nothing is.
    let own_changes = VersionVector::from_iter([(1, 9), (4, 3)]);
    assert_eq!(
        crate::sync_loro::trim_point(
            &own_changes,
            &[(VersionVector::from_iter([(1, 9)]), at(0))],
            at(40)
        ),
        VersionVector::from_iter([(1, 9)])
    );
    assert_eq!(trim(&[], at(0)), VersionVector::new());
}

/// Three devices that never leave, each opening and closing tabs, with
/// every file's trim checked after every round against what every device
/// holds.
fn trims_checked(clock: Clock) -> Vec<Document> {
    let mut w = World::new(clock);
    let base = base_doc();
    let mut devices = vec![
        w.migrated(dev_a(), 0, &base),
        w.migrated(dev_b(), 1, &base),
        w.migrated(dev_c(), 2, &base),
    ];
    for step in 0..4u128 {
        let opener = step as usize % 3;
        w.add_tab(&mut devices[opener], 20 + step);
        if step >= 2 {
            let closer = (opener + 1) % 3;
            devices[closer].doc.remove(uid(18 + step));
        }
        // A check after each device's round sees what one after each pass
        // would: only the writer passes in between, and a file trimmed past
        // another device stays so until that device passes.
        for at in 0..3 {
            w.round(&mut devices[at]);
            assert_trims_held(&w, &devices);
        }
    }
    let mut all: Vec<&mut Device> = devices.iter_mut().collect();
    w.rounds(&mut all, 2);
    assert_trims_held(&w, &devices);
    devices.into_iter().map(|device| device.doc).collect()
}

/// Every `.loro` file's trim is held by every device.
fn assert_trims_held(w: &World, devices: &[Device]) {
    let held: Vec<(DeviceId, VersionVector)> = devices
        .iter()
        .map(|device| (device.id, loro_of(device).oplog_vv()))
        .collect();
    for writer in devices {
        for store in [&w.folder, &writer.profile] {
            let root = root_of(&read_loro(&w.key, store, writer.id).snapshot);
            for (holder, vv) in &held {
                assert!(
                    root.iter().all(|id| vv.includes_id(id)),
                    "{:?}'s file is trimmed past what {holder:?} holds",
                    writer.id
                );
            }
        }
    }
}

/// Under every clock, in `outcome_is_identical_under_every_clock`, too.
#[test]
fn trims_never_pass_what_a_device_that_is_not_quiet_holds() {
    let docs = trims_checked(&true_clock);
    assert_converged(&docs);
}

/// A closed group's place survives trims past its close: a tab filed in it
/// moves once, to where the group stood, on every device, and its name
/// leaves the files.
#[test]
fn a_trim_past_a_group_close_keeps_where_the_group_stood() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let ws = ws_of(&base);
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    let mut c = w.migrated(dev_c(), 2, &base);
    let now = w.now(&a);
    a.doc.add_tab(
        ws,
        "Before",
        "https://before.example/",
        uid(19),
        dev_a(),
        now,
    );
    a.doc
        .add_group(ws, "Group of secrets", None, uid(20), dev_a(), now + 1);
    a.doc.add_tab(
        ws,
        "After",
        "https://after.example/",
        uid(22),
        dev_a(),
        now + 2,
    );
    w.rounds(&mut [&mut a, &mut b, &mut c], 1);
    let now = w.now(&a);
    a.doc
        .add_tab(uid(20), "N", "https://n.example/", uid(21), dev_a(), now);
    b.doc.remove(uid(20));
    w.round(&mut a);
    w.round(&mut b);
    w.round(&mut a);
    let place = a.doc.node(uid(21)).unwrap().placement.clone();
    assert_eq!(place.parent, Some(ws));

    // Loro trims only at a version every operation it keeps comes before or
    // after, so an edit made once every device holds the close moves it.
    w.rounds(&mut [&mut a, &mut b, &mut c], 1);
    w.rename(&mut c, uid(19), "Renamed after the close");
    w.rounds(&mut [&mut c, &mut a, &mut b], 3);
    for device in [&a, &b, &c] {
        let file = read_loro(&w.key, &w.folder, device.id);
        assert!(!root_of(&file.snapshot).is_empty());
        assert!(!keeps(&file.snapshot, "Group of secrets", &[uid(20)]));
    }
    let mut restarted: Vec<Device> = [a, b, c]
        .into_iter()
        .map(|device| Device {
            copies: FileCopies::with_peer(device.index as u64 + 70),
            ..device
        })
        .collect();
    let [x, y, z] = &mut restarted[..] else {
        unreachable!()
    };
    w.rounds(&mut [x, y, z], 2);
    for device in &restarted {
        assert_eq!(device.doc.node(uid(21)).unwrap().placement, place);
        assert_eq!(own_ops(device), 0, "no op written after the restart");
    }
}

/// A host that keeps its document from before its device rebased hands a
/// pass a version the new Loro document does not hold: the pass carries
/// only additions, and no close made while the device was away comes back.
#[test]
fn a_document_from_before_a_rebase_brings_back_nothing() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    let mut c = w.migrated(dev_c(), 2, &base);
    w.add_tab(&mut a, 10);
    w.rounds(&mut [&mut a, &mut b, &mut c], 2);
    w.later = 40 * DAY_MS;
    a.doc.remove(uid(10));
    w.add_tab(&mut a, 11);
    w.rounds(&mut [&mut a, &mut b], 3);
    w.add_tab(&mut c, 12);
    w.profile(&mut c);
    let before = c.doc.clone();
    let peer = c.copies.peer;
    w.round(&mut c);
    assert_ne!(c.copies.peer, peer, "C rebased");

    c.doc = before;
    w.rounds(&mut [&mut c, &mut a], 2);
    assert_converged(&[a.doc.clone(), c.doc.clone()]);
    assert!(c.doc.node(uid(10)).is_none(), "A's close holds");
    for id in [11, 12] {
        assert!(c.doc.node(uid(id)).is_some(), "{id}");
    }
}

/// Whether every `.loro` file `writer` keeps, in the folder and its
/// profile, is trimmed to a version `holder` holds.
fn trims_held_by(w: &World, writer: &Device, holder: &Device) -> bool {
    let held = loro_of(holder).oplog_vv();
    [&w.folder, &writer.profile].iter().all(|store| {
        root_of(&read_loro(&w.key, store, writer.id).snapshot)
            .iter()
            .all(|id| held.includes_id(id))
    })
}

/// A's own `.loro` file in `store`, rewritten as an export of `loro`
/// trimmed at its head, as a build that trimmed past its peers would leave
/// it.
fn trimmed_at_head(w: &World, store: &MemoryStore, device: DeviceId, loro: &LoroDoc) {
    let path = store::loro_path(&w.key, WS, device);
    let file = LoroFile {
        snapshot: loro
            .export(ExportMode::shallow_snapshot(&loro.oplog_frontiers()))
            .unwrap(),
        local: Vec::new(),
        vv: loro.oplog_vv(),
        seen: BTreeMap::new(),
        old_view: None,
    };
    store
        .write(&path, &loro_file::seal(&w.key, &path, &file).unwrap())
        .unwrap();
}

fn devices_quiet_to_each_other(a_first: bool) {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut d = w.migrated(dev_b(), 1, &base);
    w.add_tab(&mut a, 10);
    w.rounds(&mut [&mut a, &mut d], 2);
    // Neither lists the other's file for 40 days, and each keeps editing.
    w.hidden = vec![(dev_a(), dev_b()), (dev_b(), dev_a())];
    w.add_tab(&mut a, 20);
    w.rename(&mut a, uid(10), "Renamed on A");
    w.add_tab(&mut d, 21);
    w.rounds(&mut [&mut a, &mut d], 2);
    w.later = 40 * DAY_MS;
    w.add_tab(&mut a, 22);
    w.add_tab(&mut d, 23);
    w.rounds(&mut [&mut a, &mut d], 2);
    // A starts again from its trimmed profile file, then they meet.
    let mut a = Device {
        copies: FileCopies::with_peer(50),
        ..a
    };
    w.hidden.clear();
    if a_first {
        w.rounds(&mut [&mut a, &mut d], 2);
    } else {
        w.rounds(&mut [&mut d, &mut a], 2);
    }
    assert_converged(&[a.doc.clone(), d.doc.clone()]);
    for id in [20, 21, 22, 23] {
        assert!(a.doc.node(uid(id)).is_some(), "{id}, A first: {a_first}");
    }
    assert_eq!(name(&a.doc, uid(10)), Some("Renamed on A"));
}

#[test]
fn devices_quiet_to_each_other_lose_no_edit_whichever_meets_first() {
    devices_quiet_to_each_other(true);
    devices_quiet_to_each_other(false);
}

#[test]
fn a_rebase_with_no_shared_version_carries_tabs_and_leaves_shared_ones_to_the_peer() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let ws = ws_of(&base);
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    w.rounds(&mut [&mut a, &mut b], 1);
    // A opens a tab and renames the Workspace offline; B opens one and
    // renames the Workspace too. Each file is trimmed at its own head, past
    // what the other holds.
    w.add_tab(&mut a, 30);
    w.rename(&mut a, ws, "Renamed on A");
    w.profile(&mut a);
    w.add_tab(&mut b, 31);
    w.rename(&mut b, ws, "Renamed on B");
    w.profile(&mut b);
    trimmed_at_head(&w, &a.profile, dev_a(), loro_of(&a));
    trimmed_at_head(&w, &w.folder, dev_b(), loro_of(&b));

    let mut a = Device {
        copies: FileCopies::with_peer(60),
        ..a
    };
    w.profile(&mut a);
    let report = w.shared(&mut a);
    assert_eq!(report.errors.len(), 1, "{:?}", report.errors);
    assert_eq!(report.errors[0].device, dev_b());
    assert!(!report.errors[0].own);
    assert!(report.errors[0].reason.contains("carried over"));
    assert!(report.errors[0].reason.contains(" 1 held differently"));
    w.profile(&mut a);
    w.rounds(&mut [&mut b, &mut a], 2);
    assert_converged(&[a.doc.clone(), b.doc.clone()]);
    for doc in [&a.doc, &b.doc] {
        for id in [30, 31] {
            assert!(doc.node(uid(id)).is_some(), "{id}");
        }
        assert_eq!(name(doc, ws), Some("Renamed on B"), "B's name stands");
    }
}

#[test]
fn a_peer_missing_from_a_listing_still_holds_the_trim() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    let mut c = w.migrated(dev_c(), 2, &base);
    w.rounds(&mut [&mut a, &mut b, &mut c], 2);
    // B stops passing, and A's listing leaves B's file out.
    w.hidden = vec![(dev_a(), dev_b())];
    for n in [10, 11] {
        w.add_tab(&mut a, n);
        w.rounds(&mut [&mut a, &mut c], 2);
        assert!(trims_held_by(&w, &a, &b));
    }
    // A listing with no peer at all.
    w.hidden.push((dev_a(), dev_c()));
    w.add_tab(&mut a, 12);
    w.rounds(&mut [&mut a], 2);
    assert!(trims_held_by(&w, &a, &b));
    assert!(trims_held_by(&w, &a, &c));
    // A session that never lists B's file knows it from the profile.
    let mut a = Device {
        copies: FileCopies::with_peer(70),
        ..a
    };
    w.hidden = vec![(dev_a(), dev_b())];
    w.add_tab(&mut a, 13);
    w.rounds(&mut [&mut a, &mut c], 2);
    assert!(trims_held_by(&w, &a, &b));
}

#[test]
fn a_file_with_changes_beside_this_devices_trim_is_reported_and_kept() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    w.rounds(&mut [&mut a, &mut b], 1);
    w.add_tab(&mut a, 30);
    w.profile(&mut a);
    trimmed_at_head(&w, &a.profile, dev_a(), loro_of(&a));
    w.add_tab(&mut b, 31);
    w.round(&mut b);

    let mut a = Device {
        copies: FileCopies::with_peer(80),
        ..a
    };
    w.profile(&mut a);
    for _ in 0..2 {
        let report = w.shared(&mut a);
        assert_eq!(report.errors.len(), 1, "{:?}", report.errors);
        assert_eq!(report.errors[0].device, dev_b());
        assert!(report.errors[0].reason.contains("once its device rebases"));
        assert!(a.doc.node(uid(31)).is_none());
    }
    w.profile(&mut a);
    // B reads A's file, trimmed past it, and rebases; A then takes B's.
    w.rounds(&mut [&mut b, &mut a], 2);
    assert_converged(&[a.doc.clone(), b.doc.clone()]);
    for id in [30, 31] {
        assert!(a.doc.node(uid(id)).is_some(), "{id}");
    }
}

/// A folder whose read of one path fails, as a cloud client's placeholder
/// for a file not yet downloaded does, while its listing shows it.
struct Placeholder<'a> {
    files: &'a MemoryStore,
    unreadable: String,
}

impl StorageProvider for Placeholder<'_> {
    fn list(&self, prefix: &str) -> Result<Vec<String>, crate::types::Error> {
        self.files.list(prefix)
    }

    fn read(&self, path: &str) -> Result<Vec<u8>, crate::types::Error> {
        if path == self.unreadable {
            return Err(std::io::Error::other("not downloaded").into());
        }
        self.files.read(path)
    }

    fn write(&self, path: &str, bytes: &[u8]) -> Result<(), crate::types::Error> {
        self.files.write(path, bytes)
    }
}

/// A publishes a tab B never sees, and B starts again from a file trimmed
/// past it. A's pass that cannot read its own file in the folder meets
/// B's file: were A to rebase onto it there, its own file would hold
/// history beside A's trim, which A could never import, so A would never
/// write that file again, and B, trimmed past it too, could never take it.
#[test]
fn a_pass_that_cannot_read_its_own_file_rebases_onto_nothing() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    w.rounds(&mut [&mut a, &mut b], 1);
    w.hidden = vec![(dev_b(), dev_a())];
    w.add_tab(&mut a, 30);
    w.round(&mut a);
    w.add_tab(&mut b, 31);
    w.round(&mut b);
    trimmed_at_head(&w, &w.folder, dev_b(), loro_of(&b));
    trimmed_at_head(&w, &b.profile, dev_b(), loro_of(&b));
    let mut b = Device {
        copies: FileCopies::with_peer(81),
        ..b
    };
    w.profile(&mut b);
    w.hidden.clear();
    let mut a = Device {
        copies: FileCopies::with_peer(80),
        ..a
    };
    w.profile(&mut a);

    let peer = a.copies.peer;
    let now = w.now(&a);
    a.copies.set_timer_now(w.timer_now());
    let placeholder = Placeholder {
        files: &w.folder,
        unreadable: store::loro_path(&w.key, WS, dev_a()),
    };
    let report = pass_through(&w.key, &placeholder, Target::Shared, &mut a, now);
    assert!(report.refused_write);
    assert_eq!(a.copies.peer, peer, "A rebased without its own file");

    w.rounds(&mut [&mut a, &mut b], 2);
    w.add_tab(&mut a, 32);
    w.rounds(&mut [&mut a, &mut b], 2);
    assert_converged(&[a.doc.clone(), b.doc.clone()]);
    for id in [30, 31, 32] {
        assert!(b.doc.node(uid(id)).is_some(), "{id}");
    }
}

#[test]
fn a_device_clock_years_ahead_makes_nobody_rebase() {
    let ahead = |dev: usize, step: u64| {
        let at = true_clock(dev, step);
        if dev == 0 {
            at + 40 * YEAR as Timestamp
        } else {
            at
        }
    };
    let mut w = World::new(&ahead);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    let mut c = w.migrated(dev_c(), 2, &base);
    for n in 0..4 {
        w.add_tab(&mut a, 10 + n);
        w.add_tab(&mut b, 20 + n);
        w.rounds(&mut [&mut a, &mut b, &mut c], 1);
    }
    w.rounds(&mut [&mut a, &mut b, &mut c], 1);
    for (device, peer) in [(&a, 1), (&b, 2), (&c, 3)] {
        assert_eq!(device.copies.peer, Some(peer), "{:?} rebased", device.id);
    }
    assert_converged(&[a.doc, b.doc, c.doc]);
}

#[test]
fn with_no_timer_now_no_trim_passes_a_known_device() {
    let mut w = World::new(&true_clock);
    w.server = false;
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    let mut c = w.migrated(dev_c(), 2, &base);
    w.rounds(&mut [&mut a, &mut b, &mut c], 1);
    w.later = 40 * DAY_MS;
    for n in 0..3 {
        w.add_tab(&mut a, 10 + n);
        w.rounds(&mut [&mut a, &mut b], 2);
    }
    assert!(trims_held_by(&w, &a, &c));
    assert!(trims_held_by(&w, &b, &c));
    w.round(&mut c);
    assert_eq!(c.copies.peer, Some(3), "C imports without rebasing");
}

#[test]
fn a_session_that_passes_on_the_folder_first_trims_past_no_known_peer() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let b = w.migrated(dev_b(), 1, &base);
    let mut c = w.migrated(dev_c(), 2, &base);
    w.rounds(&mut [&mut a, &mut c], 1);
    w.hidden = vec![(dev_a(), dev_b())];
    let mut a = Device {
        copies: FileCopies::with_peer(90),
        ..a
    };
    for n in [10, 11] {
        w.add_tab(&mut a, n);
        w.shared(&mut a);
        w.round(&mut c);
        w.shared(&mut a);
        assert!(trims_held_by(&w, &a, &b));
    }
}

#[test]
fn a_profile_file_that_goes_missing_leaves_the_trim_working() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    w.rounds(&mut [&mut a, &mut b], 1);
    let mut a = Device {
        copies: FileCopies::with_peer(91),
        profile: MemoryStore::new(),
        ..a
    };
    w.add_tab(&mut a, 10);
    w.rounds(&mut [&mut a, &mut b], 1);
    w.add_tab(&mut a, 11);
    w.rounds(&mut [&mut a, &mut b], 2);
    let root = root_of(&read_loro(&w.key, &w.folder, dev_a()).snapshot);
    let tab = loro_of(&a)
        .get_map("nodes")
        .get_last_editor(&uid(11).to_string());
    assert!(tab.is_some());
    assert!(
        root.iter().any(|id| Some(id.peer) == tab),
        "A's file is trimmed past its tab: {root:?}"
    );
}

/// A closes a tab, A and D lose touch for 40 days while D edits the tab,
/// A starts again from its trimmed profile file, and they meet.
fn a_close_before_losing_touch(a_first: bool, trimmed_past_each_other: bool) {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut d = w.migrated(dev_b(), 1, &base);
    w.add_tab(&mut a, 10);
    w.rounds(&mut [&mut a, &mut d], 2);
    w.hidden = vec![(dev_a(), dev_b()), (dev_b(), dev_a())];
    a.doc.remove(uid(10));
    w.add_tab(&mut a, 30);
    w.rounds(&mut [&mut a], 2);
    w.later = 40 * DAY_MS;
    w.rename(&mut d, uid(10), "Edited on D");
    w.add_tab(&mut d, 31);
    w.rounds(&mut [&mut a, &mut d], 2);
    if trimmed_past_each_other {
        trimmed_at_head(&w, &a.profile, dev_a(), loro_of(&a));
        trimmed_at_head(&w, &w.folder, dev_b(), loro_of(&d));
    }
    let mut a = Device {
        copies: FileCopies::with_peer(50),
        ..a
    };
    w.hidden.clear();
    let (first, second) = if a_first {
        (&mut a, &mut d)
    } else {
        (&mut d, &mut a)
    };
    for _ in 0..2 {
        for device in [&mut *first, &mut *second] {
            w.profile(device);
            w.shared(device);
            w.profile(device);
        }
    }
    let case = format!("A first: {a_first}, trimmed: {trimmed_past_each_other}");
    assert_converged(&[a.doc.clone(), d.doc.clone()]);
    for doc in [&a.doc, &d.doc] {
        assert!(doc.node(uid(10)).is_none(), "A's close holds, {case}");
        for id in [30, 31] {
            assert!(doc.node(uid(id)).is_some(), "{id}, {case}");
        }
    }
}

#[test]
fn a_tab_closed_before_devices_lose_touch_stays_closed_when_they_meet() {
    for a_first in [true, false] {
        for trimmed in [false, true] {
            a_close_before_losing_touch(a_first, trimmed);
        }
    }
}

#[test]
fn a_device_alone_in_the_folder_trims_to_its_head() {
    let mut w = World::new(&true_clock);
    let mut a = w.migrated(dev_a(), 0, &base_doc());
    w.add_tab(&mut a, 10);
    w.round(&mut a);
    a.doc.remove(uid(10));
    w.round(&mut a);
    w.add_tab(&mut a, 11);
    w.round(&mut a);
    for store in [&w.folder, &a.profile] {
        let file = read_loro(&w.key, store, dev_a());
        assert_eq!(root_of(&file.snapshot), loro_of(&a).oplog_frontiers());
        assert!(!keeps(&file.snapshot, "https://10.example/", &[uid(10)]));
    }
}

#[test]
fn a_device_with_no_shared_folder_trims_its_profile_to_its_head() {
    let mut w = World::new(&true_clock);
    let mut a = w.migrated(dev_a(), 0, &base_doc());
    a.copies.set_shared_folder(false);
    w.add_tab(&mut a, 10);
    w.profile(&mut a);
    a.doc.remove(uid(10));
    w.add_tab(&mut a, 11);
    w.profile(&mut a);
    w.profile(&mut a);
    let file = read_loro(&w.key, &a.profile, dev_a());
    assert_eq!(root_of(&file.snapshot), loro_of(&a).oplog_frontiers());
    assert!(!keeps(&file.snapshot, "https://10.example/", &[uid(10)]));
}

#[test]
fn a_second_device_joining_a_trimmed_device_loses_and_reopens_nothing() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    for n in [10, 11, 12] {
        w.add_tab(&mut a, n);
    }
    w.round(&mut a);
    a.doc.remove(uid(10));
    w.rename(&mut a, uid(11), "Renamed when alone");
    w.round(&mut a);
    w.add_tab(&mut a, 13);
    w.round(&mut a);
    assert!(!root_of(&read_loro(&w.key, &w.folder, dev_a()).snapshot).is_empty());

    let mut b = w.migrated(dev_b(), 1, &Document::new());
    w.rounds(&mut [&mut b, &mut a], 2);
    w.add_tab(&mut b, 14);
    w.rounds(&mut [&mut b, &mut a], 2);
    assert_converged(&[a.doc.clone(), b.doc.clone()]);
    for doc in [&a.doc, &b.doc] {
        assert!(doc.node(uid(10)).is_none(), "the close holds");
        assert_eq!(name(doc, uid(11)), Some("Renamed when alone"));
        for id in [12, 13, 14] {
            assert!(doc.node(uid(id)).is_some(), "{id}");
        }
    }
}

#[test]
fn a_device_with_any_other_entry_in_the_folder_is_not_alone() {
    let others: [fn(&Key) -> Option<String>; 4] = [
        |_| None,
        |key| Some(store::device_path(key, WS, dev_b())),
        |key| Some(store::loro_path(key, WS, dev_c())),
        |key| {
            Some(format!(
                "{}/.something.icloud",
                store::workspace_dir(key, WS)
            ))
        },
    ];
    for other in others {
        let mut w = World::new(&true_clock);
        let mut a = w.migrated(dev_a(), 0, &base_doc());
        let extra = other(&w.key);
        if let Some(path) = &extra {
            w.folder.write(path, b"not one this build reads").unwrap();
        }
        w.add_tab(&mut a, 10);
        w.profile(&mut a);
        w.shared(&mut a);
        w.profile(&mut a);
        let root = root_of(&read_loro(&w.key, &w.folder, dev_a()).snapshot);
        assert_eq!(root.is_empty(), extra.is_some(), "{extra:?}");
    }
}

#[test]
fn a_rebase_found_partway_through_the_files_keeps_their_changes_theirs() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    let mut d = w.migrated(dev_c(), 2, &base);
    w.rounds(&mut [&mut a, &mut b, &mut d], 2);
    // A opens a tab and its profile file is trimmed at its head.
    w.add_tab(&mut a, 30);
    w.round(&mut a);
    trimmed_at_head(&w, &a.profile, dev_a(), loro_of(&a));
    // B opens a tab after holding A's. D opens one beside A's, then takes
    // A's file without listing B's.
    w.round(&mut b);
    w.add_tab(&mut b, 40);
    w.round(&mut b);
    w.add_tab(&mut d, 31);
    w.hidden = vec![(dev_c(), dev_b())];
    w.round(&mut d);
    w.hidden.clear();

    let mut a = Device {
        copies: FileCopies::with_peer(63),
        ..a
    };
    w.add_tab(&mut a, 32);
    w.profile(&mut a);
    w.shared(&mut a);
    let peer = a.copies.peer.unwrap();
    assert_ne!(peer, 63, "A rebased onto D's file");
    // A's tab made after its trim, which D's file holds, imports onto D's
    // file as it was made.
    let own = loro_of(&a)
        .get_map("nodes")
        .get_last_editor(&uid(32).to_string());
    assert_eq!(own, Some(63), "A's tab keeps its operation");
    let editor = loro_of(&a)
        .get_map("nodes")
        .get_last_editor(&uid(40).to_string());
    assert_eq!(editor, Some(2), "B's tab stays B's");
    for id in [30, 31, 32, 40] {
        assert!(a.doc.node(uid(id)).is_some(), "{id}");
    }
}

#[test]
fn a_rebase_with_no_shared_version_keeps_a_peers_close() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut d = w.migrated(dev_b(), 1, &base);
    w.add_tab(&mut a, 10);
    w.rounds(&mut [&mut a, &mut d], 2);
    // D closes the tab while A, unaware, opens another; each file is
    // trimmed at its head.
    d.doc.remove(uid(10));
    w.profile(&mut d);
    w.add_tab(&mut a, 30);
    w.profile(&mut a);
    trimmed_at_head(&w, &a.profile, dev_a(), loro_of(&a));
    trimmed_at_head(&w, &w.folder, dev_b(), loro_of(&d));
    let mut a = Device {
        copies: FileCopies::with_peer(64),
        ..a
    };
    w.profile(&mut a);
    let report = w.shared(&mut a);
    assert!(report.errors[0].reason.contains("carried over"));
    assert!(a.doc.node(uid(10)).is_none(), "D's close holds");
    assert!(a.doc.node(uid(30)).is_some());
}

#[test]
fn system_files_and_this_devices_placeholders_leave_a_device_alone() {
    let names = [
        format!(".{}.loro.icloud", dev_a()),
        format!(".{}.json.icloud", dev_a()),
        format!("._{}.loro", dev_b()),
        ".DS_Store".to_string(),
        "Icon\r".to_string(),
        "desktop.ini".to_string(),
        "Thumbs.db".to_string(),
    ];
    for name in names {
        let mut w = World::new(&true_clock);
        let mut a = w.migrated(dev_a(), 0, &base_doc());
        let path = format!("{}/{name}", store::workspace_dir(&w.key, WS));
        w.folder.write(&path, b"x").unwrap();
        w.add_tab(&mut a, 10);
        w.round(&mut a);
        let root = root_of(&read_loro(&w.key, &w.folder, dev_a()).snapshot);
        assert!(!root.is_empty(), "{name:?} left the device not alone");
    }
}

/// The nodes of `base` other than `without`, as an old view that has
/// seen every write up to `BASE + 100`, recorded in `loro` under `peer`.
fn record_view_lacking(loro: &LoroDoc, peer: u64, base: &Document, without: NodeId) {
    let view = crate::loro_file::OldView {
        seen: BTreeMap::from([(dev_a(), BASE + 100), (dev_b(), BASE + 100)]),
        ids: base
            .nodes
            .keys()
            .copied()
            .filter(|id| *id != without)
            .collect(),
    };
    loro_doc::record_view(loro, peer, &view).unwrap();
    loro.commit();
}

/// A rebase onto a file that shares no version with this device's history
/// carries the tabs only this device holds with their old-format stamps,
/// so the view that file records closes the one its device closed before
/// it moved, and keeps the view only this device recorded.
#[test]
fn a_rebase_with_no_shared_version_keeps_old_stamps_and_views() {
    let mut w = World::new(&true_clock);
    let mut base = base_doc();
    let ws = ws_of(&base);
    for n in [10, 11] {
        base.add_tab(
            ws,
            format!("T{n}"),
            format!("https://{n}.example/"),
            uid(n),
            dev_a(),
            BASE,
        );
    }
    let ours = LoroDoc::new();
    ours.set_peer_id(100).unwrap();
    loro_doc::seed(&ours, &base).unwrap();
    let own_view = crate::loro_file::OldView {
        seen: BTreeMap::new(),
        ids: base.nodes.keys().copied().collect(),
    };
    loro_doc::record_view(&ours, 101, &own_view).unwrap();
    ours.commit();
    let mut never_held = base.clone();
    never_held.nodes.remove(&uid(10));
    let theirs = LoroDoc::new();
    theirs.set_peer_id(200).unwrap();
    loro_doc::seed(&theirs, &never_held).unwrap();
    record_view_lacking(&theirs, 300, &base, uid(10));

    let profile = MemoryStore::new();
    trimmed_at_head(&w, &profile, dev_a(), &ours);
    trimmed_at_head(&w, &w.folder, dev_b(), &theirs);
    let mut a = Device {
        id: dev_a(),
        index: 0,
        profile,
        copies: FileCopies::with_peer(1),
        doc: base.clone(),
    };
    w.profile(&mut a);
    let report = w.shared(&mut a);
    assert!(report.errors[0].reason.contains("carried over"));
    w.profile(&mut a);
    assert!(a.doc.node(uid(10)).is_none(), "P's close holds");
    assert!(a.doc.node(uid(11)).is_some());
    let views = loro_doc::views(loro_of(&a));
    assert!(views.contains_key(&101), "this device's view is kept");
    assert!(views.contains_key(&300));
}

/// This device's own file in the folder, written by a session that went
/// further, records a view the document lacks: importing it closes what
/// the view closes.
#[test]
fn an_own_file_that_brings_a_view_closes_what_it_closes() {
    let mut w = World::new(&true_clock);
    let mut base = base_doc();
    let ws = ws_of(&base);
    for n in [10, 11] {
        base.add_tab(
            ws,
            format!("T{n}"),
            format!("https://{n}.example/"),
            uid(n),
            dev_a(),
            BASE,
        );
    }
    let mut a = w.migrated(dev_a(), 0, &base);
    let further = loro_of(&a).fork();
    further.set_peer_id(77).unwrap();
    record_view_lacking(&further, 300, &base, uid(10));
    write_loro(&w.key, &w.folder, dev_a(), &further, Vec::new());
    let report = w.shared(&mut a);
    assert!(report.errors.is_empty(), "{:?}", report.errors);
    w.profile(&mut a);
    assert!(a.doc.node(uid(10)).is_none(), "the view's close holds");
    assert!(a.doc.node(uid(11)).is_some());
}

/// A first time reading on a device in Loro writes nothing into Loro: a
/// rewrite of a group to pull its stamp back would be a new edit, and would
/// beat another device's rename this device has not read yet.
#[test]
fn a_first_time_reading_leaves_a_concurrent_rename_standing() {
    let mut w = World::new(&true_clock);
    let mut base = base_doc();
    let ws = ws_of(&base);
    let future = BASE + 10_000_000_000;
    base.add_tab(
        ws,
        "A's name",
        "https://10.example/",
        uid(10),
        dev_a(),
        future,
    );
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    w.rounds(&mut [&mut a, &mut b], 2);
    // Enough edits that A's next write outranks B's rename by Lamport.
    for n in 20..40 {
        w.add_tab(&mut a, n);
    }
    w.profile(&mut a);
    w.rename(&mut b, uid(10), "B's name");
    w.round(&mut b);
    let now = w.now(&a);
    let profile = std::mem::take(&mut a.profile);
    sync_remembering(
        &profile,
        &w.key,
        a.id,
        WS,
        &mut a.doc,
        now,
        Target::Profile,
        Some(now),
        &mut a.copies,
    )
    .unwrap();
    a.profile = profile;
    w.rounds(&mut [&mut a, &mut b], 2);
    assert_eq!(name(&a.doc, uid(10)), Some("B's name"));
    assert_eq!(name(&b.doc, uid(10)), Some("B's name"));
}

/// A device that once synced with a peer and then leaves its folder trims
/// its profile's file to its head, so a tab it closes leaves no address
/// behind.
#[test]
fn a_device_that_leaves_its_folder_trims_its_profile() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    w.rounds(&mut [&mut a, &mut b], 2);
    a.copies.set_shared_folder(false);
    w.add_tab(&mut a, 10);
    w.profile(&mut a);
    a.doc.remove(uid(10));
    w.add_tab(&mut a, 11);
    for _ in 0..3 {
        w.profile(&mut a);
    }
    let file = read_loro(&w.key, &a.profile, dev_a());
    assert!(
        !keeps(&file.snapshot, "https://10.example/", &[uid(10)]),
        "a closed tab's address stays in the profile's history"
    );
}

/// When the folder comes back to a device that trimmed its profile while it
/// was away, the two devices take each other's edits from the time apart.
#[test]
fn a_folder_that_comes_back_after_a_trim_loses_nothing() {
    let mut w = World::new(&true_clock);
    let base = base_doc();
    let mut a = w.migrated(dev_a(), 0, &base);
    let mut b = w.migrated(dev_b(), 1, &base);
    w.rounds(&mut [&mut a, &mut b], 2);
    a.copies.set_shared_folder(false);
    w.add_tab(&mut a, 10);
    for _ in 0..3 {
        w.profile(&mut a);
    }
    w.add_tab(&mut b, 11);
    w.rounds(&mut [&mut b], 2);
    a.copies.set_shared_folder(true);
    w.rounds(&mut [&mut a, &mut b], 3);
    for device in [&a, &b] {
        assert!(device.doc.node(uid(10)).is_some());
        assert!(device.doc.node(uid(11)).is_some());
    }
}

/// A peer whose file claims operations this device never imports holds
/// closed maps back only until it is gone, as it holds the trim.
#[test]
fn a_peer_file_that_never_imports_holds_closed_maps_until_it_is_gone() {
    let mut w = World::new(&true_clock);
    let mut a = w.migrated(dev_a(), 0, &base_doc());
    w.add_tab(&mut a, 10);
    w.rounds(&mut [&mut a], 2);
    let path = store::loro_path(&w.key, WS, dev_c());
    let stuck = LoroFile {
        snapshot: b"not an export".to_vec(),
        local: Vec::new(),
        vv: VersionVector::from_iter([(9999, 5)]),
        seen: BTreeMap::new(),
        old_view: None,
    };
    w.folder
        .write(&path, &loro_file::seal(&w.key, &path, &stuck).unwrap())
        .unwrap();
    let passes = |w: &mut World, a: &mut Device| {
        for _ in 0..3 {
            w.profile(a);
            w.shared(a);
            w.profile(a);
        }
    };
    passes(&mut w, &mut a);
    a.doc.remove(uid(10));
    passes(&mut w, &mut a);
    let held = |a: &Device| loro_doc::closed_holding_values(loro_of(a)).contains(&uid(10));
    assert!(held(&a), "the stuck peer is not gone");
    w.later += 91 * DAY as Timestamp;
    passes(&mut w, &mut a);
    assert!(!held(&a), "the closed tab's map stays");
}
