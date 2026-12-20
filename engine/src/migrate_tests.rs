// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! Moving a document from its `.json` file to Loro: devices that sync in the
//! old format, then update one at a time and move, each with a profile store
//! and one shared folder, passing as the hosts do.

use std::collections::BTreeMap;

use loro::LoroDoc;

use crate::crypto::Key;
use crate::loro_doc;
use crate::loro_file::{self, LoroFile};
use crate::store::{self, DeviceId, MemoryStore, StorageProvider};
use crate::sync::{FileCopies, SyncReport, Target, sync_remembering};
use crate::types::test_support::{base_doc, dev_a, dev_b, test_device, test_key, uid, ws_of};
use crate::types::{Document, NodeId, Timestamp};

const WS: &str = "workspaces";

fn dev_c() -> DeviceId {
    DeviceId::from_bytes([0xc; 16])
}

struct Device {
    id: DeviceId,
    profile: MemoryStore,
    copies: FileCopies,
    doc: Document,
    sessions: u64,
}

struct World {
    key: Key,
    folder: MemoryStore,
    now: Timestamp,
    /// Paths the folder's listing leaves out, as a cloud client's does
    /// before a file has arrived.
    hidden: Vec<String>,
    /// Older bytes a read of the folder returns in place of a file's, as a
    /// cloud client that has not downloaded its latest version does.
    stale: BTreeMap<String, Vec<u8>>,
    /// Added to every peer a device's session takes, so a test can run
    /// under other peers and so another order of Loro's tie-breaks.
    peers: u64,
}

/// The folder as a listing that leaves out `hidden` shows it.
struct Hiding<'a> {
    files: &'a MemoryStore,
    hidden: &'a [String],
    stale: &'a BTreeMap<String, Vec<u8>>,
}

impl StorageProvider for Hiding<'_> {
    fn list(&self, prefix: &str) -> Result<Vec<String>, crate::types::Error> {
        let mut listed = self.files.list(prefix)?;
        listed.retain(|path| !self.hidden.contains(path));
        Ok(listed)
    }

    fn read(&self, path: &str) -> Result<Vec<u8>, crate::types::Error> {
        match self.stale.get(path) {
            Some(bytes) => Ok(bytes.clone()),
            None => self.files.read(path),
        }
    }

    fn write(&self, path: &str, bytes: &[u8]) -> Result<(), crate::types::Error> {
        self.files.write(path, bytes)
    }
}

impl World {
    fn new() -> Self {
        World {
            key: test_key(),
            folder: MemoryStore::new(),
            now: 1_800_000_000_000,
            hidden: Vec::new(),
            stale: BTreeMap::new(),
            peers: 0,
        }
    }

    fn tick(&mut self) -> Timestamp {
        self.now += 1000;
        self.now
    }

    /// A device on the old format, holding [`base_doc`].
    fn old(&self, id: DeviceId) -> Device {
        Device {
            id,
            profile: MemoryStore::new(),
            copies: FileCopies::default(),
            doc: base_doc(),
            sessions: 0,
        }
    }

    fn pass_on<S: StorageProvider>(
        &mut self,
        store: &S,
        target: Target,
        device: &mut Device,
    ) -> SyncReport {
        let now = self.tick();
        device.copies.set_timer_now(Some(now));
        sync_remembering(
            store,
            &self.key,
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

    fn profile(&mut self, device: &mut Device) -> SyncReport {
        let profile = std::mem::take(&mut device.profile);
        let report = self.pass_on(&profile, Target::Profile, device);
        device.profile = profile;
        report
    }

    fn shared(&mut self, device: &mut Device) -> SyncReport {
        let folder = std::mem::take(&mut self.folder);
        let hidden = std::mem::take(&mut self.hidden);
        let stale = std::mem::take(&mut self.stale);
        let listed = Hiding {
            files: &folder,
            hidden: &hidden,
            stale: &stale,
        };
        let report = self.pass_on(&listed, Target::Shared, device);
        self.folder = folder;
        self.hidden = hidden;
        self.stale = stale;
        report
    }

    /// A host's whole pass: local, shared, local again.
    fn round(&mut self, device: &mut Device) {
        for report in [
            self.profile(device),
            self.shared(device),
            self.profile(device),
        ] {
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
        let now = self.tick();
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

    fn rename(&mut self, device: &mut Device, n: u128, name: &str) {
        let now = self.tick();
        device.doc.rename(uid(n), name, device.id, now);
    }

    /// Restarts `device` on this build, which moves its documents: a fresh
    /// document and fresh copies, on the same profile.
    fn update(&self, device: &mut Device) {
        device.sessions += 1;
        let mut copies = FileCopies::with_peer(
            self.peers
                .wrapping_add(device.id.as_bytes()[0] as u64 * 100 + device.sessions),
        );
        copies.set_moves_to_loro(true);
        device.copies = copies;
        device.doc = Document::new();
    }

    /// Updates `device` and runs its passes until it has moved and met the
    /// folder: a profile pass backs up and the next commits, then a shared
    /// pass backs up and the next reconciles.
    fn update_and_move(&mut self, device: &mut Device) {
        self.update(device);
        self.rounds(&mut [device], 3);
        assert!(moved(&self.key, &device.profile, device.id));
        assert!(
            read_loro(&self.key, &device.profile, device.id)
                .old_view
                .is_none()
        );
    }
}

fn read_loro(key: &Key, store: &MemoryStore, device: DeviceId) -> LoroFile {
    let path = store::loro_path(key, WS, device);
    loro_file::open(key, &path, &store.read(&path).unwrap()).unwrap()
}

fn moved(key: &Key, store: &MemoryStore, device: DeviceId) -> bool {
    store.read(&store::loro_path(key, WS, device)).is_ok()
}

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

fn copy_of(store: &MemoryStore) -> MemoryStore {
    let copy = MemoryStore::new();
    for (path, bytes) in files(store) {
        copy.write(&path, &bytes).unwrap();
    }
    copy
}

fn name(doc: &Document, n: u128) -> Option<&str> {
    doc.node(uid(n)).map(|node| node.content.name.as_str())
}

fn assert_converged(docs: &[&Document]) {
    for doc in &docs[1..] {
        assert_eq!(
            doc.shared_state_json().unwrap(),
            docs[0].shared_state_json().unwrap()
        );
    }
}

/// Devices on the old format that open `tabs` on the first and sync until
/// every one holds them.
fn old_fleet(w: &mut World, ids: &[DeviceId], tabs: &[u128]) -> Vec<Device> {
    let mut devices: Vec<Device> = ids.iter().map(|id| w.old(*id)).collect();
    // A host's first pass reads the profile before anyone edits.
    for device in &mut devices {
        w.profile(device);
    }
    for n in tabs {
        w.add_tab(&mut devices[0], *n);
    }
    for _ in 0..2 {
        for device in &mut devices {
            w.round(device);
        }
    }
    for device in &devices {
        for n in tabs {
            assert!(device.doc.node(uid(*n)).is_some());
        }
    }
    devices
}

#[test]
fn the_first_pass_writes_only_the_backup() {
    let mut w = World::new();
    let mut a = old_fleet(&mut w, &[dev_a()], &[10]).remove(0);
    let before = files(&a.profile);
    w.update(&mut a);
    let report = w.profile(&mut a);
    assert!(report.errors.is_empty(), "{:?}", report.errors);
    let after = files(&a.profile);
    let json = store::device_path(&w.key, WS, dev_a());
    let backup = store::premigration_path(&w.key, WS, dev_a());
    let mut expected = before.clone();
    expected.insert(backup, before[&json].clone());
    assert_eq!(after, expected, "the backup is the only write");
    assert!(a.doc.node(uid(10)).is_some(), "the pass read the old file");
}

#[test]
fn a_backup_that_differs_stops_the_migration() {
    let mut w = World::new();
    let mut a = old_fleet(&mut w, &[dev_a()], &[10]).remove(0);
    w.update(&mut a);
    w.profile(&mut a);
    let backup = store::premigration_path(&w.key, WS, dev_a());
    let json = store::device_path(&w.key, WS, dev_a());
    a.profile.write(&backup, b"not the file").unwrap();

    w.profile(&mut a);
    assert!(!moved(&w.key, &a.profile, dev_a()), "no commit");
    assert_eq!(
        a.profile.read(&backup).unwrap(),
        a.profile.read(&json).unwrap(),
        "the backup is taken again"
    );
    w.profile(&mut a);
    assert!(moved(&w.key, &a.profile, dev_a()));
}

#[test]
fn the_commit_writes_the_loro_file() {
    let mut w = World::new();
    let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b()], &[10, 11]);
    let mut a = fleet.remove(0);
    let json = store::device_path(&w.key, WS, dev_a());
    let old_json = a.profile.read(&json).unwrap();
    w.update(&mut a);
    w.profile(&mut a);
    w.profile(&mut a);

    let file = read_loro(&w.key, &a.profile, dev_a());
    let view = file.old_view.as_ref().expect("the old view is kept");
    assert_eq!(view.ids, a.doc.nodes.keys().copied().collect());
    assert_eq!(view.seen, a.doc.seen);
    let loro = LoroDoc::new();
    loro.import(&file.snapshot).unwrap();
    assert_eq!(loro_doc::to_document(&loro).unwrap().nodes, a.doc.nodes);
    assert_eq!(
        a.profile.read(&json).unwrap(),
        old_json,
        "the old file stays"
    );
    for id in [uid(10), uid(11)] {
        let meta = loro_doc::node_meta(&loro, id).unwrap().unwrap();
        assert!(!meta.native, "a seed is no local edit");
        assert!(!meta.legacy.is_empty());
    }

    // An edit made before the next pass reaches Loro as an edit.
    a.doc.remove(uid(11));
    w.profile(&mut a);
    let loro = LoroDoc::new();
    loro.import(&read_loro(&w.key, &a.profile, dev_a()).snapshot)
        .unwrap();
    assert!(loro_doc::is_closed(&loro, uid(11)));
}

#[test]
fn two_devices_seeding_at_once_make_one_node_per_uuid() {
    let mut w = World::new();
    let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b()], &[10]);
    let mut b = fleet.pop().unwrap();
    let mut a = fleet.pop().unwrap();
    w.add_tab(&mut b, 11);
    w.profile(&mut b);
    for device in [&mut a, &mut b] {
        w.update(device);
        w.profile(device);
        w.profile(device);
        w.shared(device);
    }
    // Each meets the folder before the other's file is there.
    let before = copy_of(&w.folder);
    w.shared(&mut a);
    let mut alone = std::mem::replace(&mut w.folder, before);
    w.shared(&mut b);
    let b_file = store::loro_path(&w.key, WS, dev_b());
    alone
        .write(&b_file, &w.folder.read(&b_file).unwrap())
        .unwrap();
    std::mem::swap(&mut w.folder, &mut alone);

    w.rounds(&mut [&mut a, &mut b], 2);
    assert_converged(&[&a.doc, &b.doc]);
    let loro = a.copies.loro.as_ref().unwrap().doc();
    let held = loro.get_map("nodes").keys().count();
    assert_eq!(held, 3, "the workspace and two tabs, once each");
    assert_eq!(name(&a.doc, 10), Some("T10"));
    assert_eq!(name(&a.doc, 11), Some("T11"));
}

#[test]
fn a_tab_closed_before_updating_closes_in_loro() {
    let mut w = World::new();
    let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b()], &[10, 11]);
    let mut b = fleet.pop().unwrap();
    let mut a = fleet.pop().unwrap();
    w.update_and_move(&mut a);

    b.doc.remove(uid(10));
    w.round(&mut b);
    w.update_and_move(&mut b);
    w.rounds(&mut [&mut a, &mut b], 2);

    assert_converged(&[&a.doc, &b.doc]);
    assert!(a.doc.node(uid(10)).is_none(), "the close moved with B");
    assert!(a.doc.node(uid(11)).is_some());
}

#[test]
fn a_tab_closed_on_a_loro_peer_stays_closed_after_a_late_seed() {
    let mut w = World::new();
    let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b()], &[10, 11]);
    let mut b = fleet.pop().unwrap();
    let mut a = fleet.pop().unwrap();
    w.update_and_move(&mut a);
    a.doc.remove(uid(10));
    w.round(&mut a);
    w.rename(&mut b, 11, "Renamed on B before it updated");
    w.round(&mut b);

    w.update_and_move(&mut b);
    w.rounds(&mut [&mut a, &mut b], 2);

    assert_converged(&[&a.doc, &b.doc]);
    assert!(b.doc.node(uid(10)).is_none(), "A's close holds");
    assert_eq!(name(&a.doc, 11), Some("Renamed on B before it updated"));
}

#[test]
fn a_native_tab_is_never_closed_by_a_migration() {
    // A tab born in Loro is in no old view, so no device's absence closes
    // it. A tab in an old view that a device closed before updating stays
    // closed, even against an edit made in Loro, as a close beats an edit.
    let mut w = World::new();
    let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b()], &[10]);
    let mut b = fleet.pop().unwrap();
    let mut a = fleet.pop().unwrap();
    w.update_and_move(&mut a);
    // A's clock is far behind, so B's watermark for A covers these stamps,
    // as it would a tab B saw and closed.
    let ws = ws_of(&a.doc);
    a.doc
        .add_tab(ws, "Native", "https://n.example/", uid(20), dev_a(), 5);
    a.doc.rename(uid(10), "Renamed in Loro", dev_a(), 6);
    w.round(&mut a);
    b.doc.remove(uid(10));
    w.round(&mut b);

    w.update_and_move(&mut b);
    w.rounds(&mut [&mut a, &mut b], 2);

    assert_converged(&[&a.doc, &b.doc]);
    assert_eq!(name(&b.doc, 20), Some("Native"));
    assert!(a.doc.node(uid(10)).is_none(), "B's close holds");
}

#[test]
fn offline_migration_reconciles_at_first_exchange() {
    let mut w = World::new();
    let tabs = [10, 11, 12, 13, 14];
    let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b(), dev_c()], &tabs);
    let mut c = fleet.pop().unwrap();
    let mut b = fleet.pop().unwrap();
    let mut a = fleet.pop().unwrap();
    // Before A updates: A closes 12 and renames 14 in the old format, and
    // keeps them to its profile.
    a.doc.remove(uid(12));
    w.rename(&mut a, 14, "Renamed on A while old");
    w.profile(&mut a);

    w.update_and_move(&mut b);
    w.update_and_move(&mut c);
    b.doc.remove(uid(10));
    w.rename(&mut c, 11, "Renamed on C");
    w.rounds(&mut [&mut b, &mut c], 2);

    // A updates with the folder out of reach, and keeps working.
    w.update(&mut a);
    for _ in 0..3 {
        w.profile(&mut a);
    }
    assert!(moved(&w.key, &a.profile, dev_a()));
    a.doc.remove(uid(13));
    w.add_tab(&mut a, 20);
    w.profile(&mut a);

    w.rounds(&mut [&mut a, &mut b, &mut c], 3);
    assert_converged(&[&a.doc, &b.doc, &c.doc]);
    for closed in [10, 12, 13] {
        assert!(a.doc.node(uid(closed)).is_none(), "{closed} came back");
    }
    assert_eq!(name(&a.doc, 11), Some("Renamed on C"));
    assert_eq!(name(&a.doc, 14), Some("Renamed on A while old"));
    assert_eq!(name(&a.doc, 20), Some("T20"));
}

#[test]
fn a_single_device_with_no_folder_migrates() {
    let mut w = World::new();
    let mut a = w.old(dev_a());
    a.copies.set_shared_folder(false);
    w.add_tab(&mut a, 10);
    w.add_tab(&mut a, 11);
    w.profile(&mut a);
    let json = store::device_path(&w.key, WS, dev_a());
    let old_json = a.profile.read(&json).unwrap();

    w.update(&mut a);
    a.copies.set_shared_folder(false);
    for _ in 0..3 {
        let report = w.profile(&mut a);
        assert!(report.errors.is_empty(), "{:?}", report.errors);
    }
    a.doc.remove(uid(10));
    w.add_tab(&mut a, 12);
    w.profile(&mut a);
    w.profile(&mut a);
    assert_eq!(a.profile.read(&json).unwrap(), old_json);

    // The next session starts from the Loro file.
    w.update(&mut a);
    a.copies.set_shared_folder(false);
    w.profile(&mut a);
    assert!(a.doc.node(uid(10)).is_none());
    assert!(a.doc.node(uid(11)).is_some());
    assert!(a.doc.node(uid(12)).is_some());
    let file = read_loro(&w.key, &a.profile, dev_a());
    let loro = a.copies.loro.as_ref().unwrap().doc();
    assert_eq!(
        LoroDoc::decode_import_blob_meta(&file.snapshot, false)
            .unwrap()
            .start_frontiers,
        loro.oplog_frontiers(),
        "alone, it trims to its head"
    );
}

/// A device whose seed meets a folder whose files were trimmed past it
/// keeps every edit made in Loro since, and every close.
#[test]
fn a_seed_never_overrides_a_peers_later_edit_or_close() {
    let mut w = World::new();
    let tabs = [10, 11, 12];
    let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b(), dev_c()], &tabs);
    let mut c = fleet.pop().unwrap();
    let mut b = fleet.pop().unwrap();
    let mut a = fleet.pop().unwrap();
    w.update_and_move(&mut a);
    w.update_and_move(&mut c);
    // C's clock is far behind: its stamps say nothing about order.
    c.doc.rename(uid(10), "Renamed on C", dev_c(), 7);
    c.doc.remove(uid(11));
    w.rounds(&mut [&mut a, &mut c], 4);
    let root =
        LoroDoc::decode_import_blob_meta(&read_loro(&w.key, &w.folder, dev_a()).snapshot, false)
            .unwrap()
            .start_frontiers;
    assert!(!root.is_empty(), "A's file is trimmed");
    w.rename(&mut b, 12, "Renamed on B while old");
    w.profile(&mut b);

    w.update_and_move(&mut b);
    w.rounds(&mut [&mut a, &mut b, &mut c], 2);
    assert_converged(&[&a.doc, &b.doc, &c.doc]);
    assert_eq!(name(&b.doc, 10), Some("Renamed on C"));
    assert!(b.doc.node(uid(11)).is_none());
    assert_eq!(name(&a.doc, 12), Some("Renamed on B while old"));
}

/// A profile restored from a backup taken before the update holds only the
/// `.json` file. The folder holds what the device did since in Loro.
#[test]
fn a_profile_restored_without_its_loro_file_moves_again_and_loses_nothing() {
    let mut w = World::new();
    let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b()], &[10, 11, 12]);
    let mut b = fleet.pop().unwrap();
    let mut a = fleet.pop().unwrap();
    let backup = copy_of(&a.profile);
    w.update_and_move(&mut a);
    w.update_and_move(&mut b);
    a.doc.remove(uid(10));
    w.add_tab(&mut a, 20);
    b.doc.remove(uid(11));
    w.rounds(&mut [&mut a, &mut b], 2);

    a.profile = backup;
    w.update_and_move(&mut a);
    w.rounds(&mut [&mut a, &mut b], 2);
    assert_converged(&[&a.doc, &b.doc]);
    assert!(a.doc.node(uid(10)).is_none(), "A's own close holds");
    assert!(a.doc.node(uid(11)).is_none(), "B's close holds");
    assert!(a.doc.node(uid(12)).is_some());
    assert_eq!(name(&a.doc, 20), Some("T20"));
}

/// A device that has moved is alone in the folder only with no other
/// device's file there, an old-format one included. Its own `.json` file
/// and backup leave it alone.
#[test]
fn a_moved_device_trims_to_its_head_only_with_no_old_device_beside_it() {
    for with_old_peer in [false, true] {
        let mut w = World::new();
        let ids: &[DeviceId] = if with_old_peer {
            &[dev_a(), dev_b()]
        } else {
            &[dev_a()]
        };
        let mut fleet = old_fleet(&mut w, ids, &[10]);
        let mut a = fleet.remove(0);
        w.update_and_move(&mut a);
        a.doc.remove(uid(10));
        w.rounds(&mut [&mut a], 2);
        let file = read_loro(&w.key, &w.folder, dev_a());
        let root = LoroDoc::decode_import_blob_meta(&file.snapshot, false)
            .unwrap()
            .start_frontiers;
        assert_eq!(root.is_empty(), with_old_peer, "{with_old_peer}");
    }
}

#[test]
fn coverage_reads_stamps_as_the_old_absence_rule_does() {
    use crate::migrate::covered;
    let seen = BTreeMap::from([(dev_a(), 100), (dev_b(), 0)]);
    let legacy = |stamps: &[(&str, Option<DeviceId>, Timestamp)]| {
        stamps
            .iter()
            .map(|(key, by, at)| (key.to_string(), (*by, *at)))
            .collect::<BTreeMap<_, _>>()
    };
    assert!(!covered(&legacy(&[]), &seen), "no stamps");
    assert!(
        !covered(&legacy(&[("content", None, 0)]), &seen),
        "unwritten"
    );
    assert!(covered(&legacy(&[("content", Some(dev_a()), 100)]), &seen));
    assert!(!covered(&legacy(&[("content", Some(dev_a()), 101)]), &seen));
    assert!(
        !covered(&legacy(&[("content", None, 5)]), &seen),
        "no writer"
    );
    assert!(!covered(&legacy(&[("content", Some(dev_c()), 1)]), &seen));
    // A stamp at the epoch, from a clock that read zero, is a write.
    assert!(covered(&legacy(&[("content", Some(dev_b()), 0)]), &seen));
    assert!(!covered(&legacy(&[("content", Some(dev_c()), 0)]), &seen));
    assert!(covered(
        &legacy(&[("content", Some(dev_a()), 50), ("placement", None, 0)]),
        &seen
    ));
    assert!(!covered(
        &legacy(&[
            ("content", Some(dev_a()), 50),
            ("placement", Some(dev_a()), 150)
        ]),
        &seen
    ));
}

/// A tab another device opened while on the old format, and moved before
/// this device saw it, is one this device never saw, and stays.
#[test]
fn a_tab_this_device_never_saw_stays_when_it_moves() {
    let mut w = World::new();
    let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b()], &[10]);
    let mut b = fleet.pop().unwrap();
    let mut a = fleet.pop().unwrap();
    w.add_tab(&mut a, 30);
    w.profile(&mut a);
    w.update_and_move(&mut a);
    w.update_and_move(&mut b);
    w.rounds(&mut [&mut a, &mut b], 2);
    assert_converged(&[&a.doc, &b.doc]);
    assert_eq!(name(&b.doc, 30), Some("T30"));
}

/// An old-format edit newer than the one a moved device carried into Loro
/// still wins when its device moves, because the carried value took its
/// old-format stamp with it.
#[test]
fn a_newer_old_format_edit_wins_over_one_already_carried_into_loro() {
    let mut w = World::new();
    let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b(), dev_c()], &[10]);
    let mut c = fleet.pop().unwrap();
    let mut b = fleet.pop().unwrap();
    let mut a = fleet.pop().unwrap();
    w.update_and_move(&mut a);
    w.rename(&mut b, 10, "Renamed on B while old");
    w.profile(&mut b);
    w.rename(&mut c, 10, "Renamed on C later while old");
    w.profile(&mut c);
    w.update_and_move(&mut b);
    w.rounds(&mut [&mut a, &mut b], 1);
    assert_eq!(name(&a.doc, 10), Some("Renamed on B while old"));

    w.update_and_move(&mut c);
    w.rounds(&mut [&mut a, &mut b, &mut c], 2);
    assert_converged(&[&a.doc, &b.doc, &c.doc]);
    assert_eq!(name(&a.doc, 10), Some("Renamed on C later while old"));
}

/// Edits made in Loro on both sides, to different fields of one tab, both
/// stand, and so does a field only the moving device's copy carries. Two
/// edits to one field are both edits made in Loro, and Loro's order picks
/// one for every device.
#[test]
fn edits_made_in_loro_on_both_sides_each_keep_their_field() {
    let mut w = World::new();
    let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b()], &[10, 11]);
    let mut b = fleet.pop().unwrap();
    let mut a = fleet.pop().unwrap();
    a.doc
        .node_mut(uid(10))
        .unwrap()
        .extra
        .insert("mine".into(), "old".into());
    w.rounds(&mut [&mut a, &mut b], 2);
    w.update_and_move(&mut a);
    let now = w.tick();
    a.doc
        .set_appearance(uid(10), None, Some("A".into()), None, dev_a(), now);
    a.doc
        .node_mut(uid(11))
        .unwrap()
        .extra
        .insert("later".into(), "from A".into());
    w.round(&mut a);

    // B moves with the folder out of reach, and edits in Loro.
    w.update(&mut b);
    for _ in 0..3 {
        w.profile(&mut b);
    }
    w.rename(&mut b, 10, "Renamed on B in Loro");
    b.doc
        .node_mut(uid(10))
        .unwrap()
        .extra
        .insert("mine".into(), "from B".into());
    b.doc
        .node_mut(uid(11))
        .unwrap()
        .extra
        .insert("later".into(), "from B".into());
    b.doc.extra.insert("only_b".into(), "b".into());
    w.profile(&mut b);

    w.rounds(&mut [&mut b, &mut a], 3);
    assert_converged(&[&a.doc, &b.doc]);
    let tab = a.doc.node(uid(10)).unwrap();
    assert_eq!(tab.content.name, "Renamed on B in Loro");
    assert_eq!(tab.extra["mine"], "from B");
    assert_eq!(tab.appearance.emoji.as_deref(), Some("A"));
    let later = &a.doc.node(uid(11)).unwrap().extra["later"];
    assert!(later == "from A" || later == "from B", "{later}");
    assert_eq!(a.doc.extra["only_b"], "b");
}

/// A field without a stamp that only the moving device's copy holds is
/// added, and one the folder already holds stands.
#[test]
fn unstamped_fields_the_folder_lacks_are_added() {
    let mut w = World::new();
    let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b()], &[10, 11]);
    let mut b = fleet.pop().unwrap();
    let mut a = fleet.pop().unwrap();
    w.update_and_move(&mut a);
    a.doc.extra.insert("both".into(), "from A".into());
    a.doc
        .node_mut(uid(11))
        .unwrap()
        .extra
        .insert("both".into(), "from A".into());
    w.round(&mut a);
    b.doc
        .node_mut(uid(10))
        .unwrap()
        .extra
        .insert("later".into(), "from B".into());
    b.doc
        .node_mut(uid(11))
        .unwrap()
        .extra
        .insert("both".into(), "from B".into());
    b.doc.extra.insert("both".into(), "from B".into());
    b.doc.extra.insert("only_b".into(), "b".into());
    w.profile(&mut b);

    w.update_and_move(&mut b);
    w.rounds(&mut [&mut a, &mut b], 2);
    assert_converged(&[&a.doc, &b.doc]);
    assert_eq!(a.doc.node(uid(10)).unwrap().extra["later"], "from B");
    assert_eq!(a.doc.node(uid(11)).unwrap().extra["both"], "from A");
    assert_eq!(a.doc.extra["only_b"], "b");
    assert_eq!(a.doc.extra["both"], "from A");
}

#[test]
fn the_folder_copy_is_backed_up_before_its_loro_file_is_written() {
    let mut w = World::new();
    let mut a = old_fleet(&mut w, &[dev_a()], &[10]).remove(0);
    let json = store::device_path(&w.key, WS, dev_a());
    let backup = store::premigration_path(&w.key, WS, dev_a());
    let loro = store::loro_path(&w.key, WS, dev_a());
    w.update(&mut a);
    w.profile(&mut a);
    w.profile(&mut a);
    w.shared(&mut a);
    assert_eq!(
        w.folder.read(&backup).unwrap(),
        w.folder.read(&json).unwrap()
    );
    assert!(
        w.folder.read(&loro).is_err(),
        "the backup pass writes only it"
    );
    let report = w.shared(&mut a);
    assert!(report.errors.is_empty(), "{:?}", report.errors);
    assert!(w.folder.read(&loro).is_ok());
}

/// A moved device whose host passes over the folder first in a session
/// takes the document up from its file there, and writes nothing in the old
/// format.
#[test]
fn a_moved_device_passing_over_the_folder_first_stays_on_loro() {
    let mut w = World::new();
    let mut a = old_fleet(&mut w, &[dev_a()], &[10]).remove(0);
    w.update_and_move(&mut a);
    a.doc.remove(uid(10));
    w.round(&mut a);
    let json = store::device_path(&w.key, WS, dev_a());
    w.update(&mut a);
    w.shared(&mut a);
    let after = w.folder.read(&json).unwrap();
    assert!(crate::crypto::is_loro_format(&after), "at most the stub");
    assert!(a.copies.loro.is_some());
    assert!(a.doc.node(uid(10)).is_none());
}

/// A peer's file the folder lists and that does not import holds the move
/// back, and is reported. Once it imports, the move goes on.
#[test]
fn a_move_waits_for_every_peer_file_it_lists() {
    let mut w = World::new();
    let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b()], &[10]);
    let mut b = fleet.pop().unwrap();
    let mut a = fleet.pop().unwrap();
    w.update_and_move(&mut a);
    a.doc.remove(uid(10));
    w.round(&mut a);
    let path = store::loro_path(&w.key, WS, dev_c());
    let file = LoroFile {
        snapshot: b"not an export".to_vec(),
        local: Vec::new(),
        vv: Default::default(),
        seen: BTreeMap::new(),
        old_view: None,
    };
    w.folder
        .write(&path, &loro_file::seal(&w.key, &path, &file).unwrap())
        .unwrap();

    w.update(&mut b);
    for _ in 0..3 {
        w.profile(&mut b);
    }
    w.shared(&mut b);
    let folder_file = store::loro_path(&w.key, WS, dev_b());
    for _ in 0..2 {
        let report = w.shared(&mut b);
        assert_eq!(report.errors.len(), 1, "{:?}", report.errors);
        assert_eq!(report.errors[0].device, dev_c());
        assert!(!report.errors[0].own, "{:?}", report.errors);
        w.profile(&mut b);
        assert!(read_loro(&w.key, &b.profile, dev_b()).old_view.is_some());
        assert!(w.folder.read(&folder_file).is_err(), "nothing published");
    }

    // The device writes its file again, and it imports.
    let empty = LoroDoc::new();
    let file = LoroFile {
        snapshot: empty.export(loro::ExportMode::Snapshot).unwrap(),
        ..file
    };
    w.folder
        .write(&path, &loro_file::seal(&w.key, &path, &file).unwrap())
        .unwrap();
    // A pass retakes the backup the old format's passes changed, and the
    // next reconciles.
    w.rounds(&mut [&mut b], 2);
    assert!(read_loro(&w.key, &b.profile, dev_b()).old_view.is_none());
    assert!(b.doc.node(uid(10)).is_none(), "A's close holds");
}

/// Device A moves alone and trims its file to its head. Device C moves
/// while A's `.loro` file is left out of the listing, and publishes a
/// history beside A's trim. Both start again before their reconcile is
/// kept, so each reconciles once more with two files no order imports
/// together. Each file imports on its own, so neither holds the other's
/// move back: both reconcile, C rebases onto A's file, and they meet.
#[test]
fn moves_go_on_past_files_that_import_alone_but_not_together() {
    let mut w = World::new();
    let mut a = old_fleet(&mut w, &[dev_a()], &[10]).remove(0);
    let mut c = Device {
        doc: Document::new(),
        ..w.old(dev_c())
    };
    w.profile(&mut c);
    w.update(&mut c);
    w.profile(&mut c);
    w.update(&mut a);
    w.profile(&mut a);
    w.profile(&mut c);
    w.hidden.push(store::loro_path(&w.key, WS, dev_a()));
    w.round(&mut a);
    w.shared(&mut a);
    w.update(&mut a);
    w.profile(&mut a);
    w.shared(&mut c);
    w.update(&mut c);
    w.profile(&mut c);
    w.hidden.clear();
    for _ in 0..3 {
        w.profile(&mut a);
        w.shared(&mut a);
        w.profile(&mut a);
        w.profile(&mut c);
        w.shared(&mut c);
        w.profile(&mut c);
    }
    for device in [&a, &c] {
        let file = read_loro(&w.key, &device.profile, device.id);
        assert!(file.old_view.is_none(), "{:?} reconciled", device.id);
        assert!(device.doc.node(uid(10)).is_some());
    }
    assert_converged(&[&a.doc, &c.doc]);
}

/// A peer's file that reaches the folder only after this device moved holds
/// a close the seed never saw, and a rename made in Loro. Both hold, though
/// the seed wrote the tab after many others.
#[test]
fn a_peer_file_that_arrives_after_the_move_keeps_its_close_and_rename() {
    let mut w = World::new();
    let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b()], &[900, 901]);
    let mut b = fleet.pop().unwrap();
    let mut a = fleet.pop().unwrap();
    w.update_and_move(&mut a);
    a.doc.remove(uid(900));
    w.rename(&mut a, 901, "Renamed on A in Loro");
    w.round(&mut a);
    for n in 100..200 {
        w.add_tab(&mut b, n);
    }
    w.profile(&mut b);
    w.hidden = vec![store::loro_path(&w.key, WS, dev_a())];
    w.update_and_move(&mut b);
    w.hidden.clear();
    w.rounds(&mut [&mut a, &mut b], 2);
    assert_converged(&[&a.doc, &b.doc]);
    assert!(b.doc.node(uid(900)).is_none(), "A's close holds");
    assert_eq!(name(&b.doc, 901), Some("Renamed on A in Loro"));
    assert!(b.doc.node(uid(150)).is_some());
}

/// A close made before the first device moved holds once that device's
/// `.json` in the folder is a stub, through the old view its document
/// records.
#[test]
fn a_close_made_before_the_first_move_holds_after_its_stub() {
    let mut w = World::new();
    let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b()], &[10, 11]);
    let mut b = fleet.pop().unwrap();
    let mut a = fleet.pop().unwrap();
    a.doc.remove(uid(10));
    w.round(&mut a);
    w.update_and_move(&mut a);
    let json = store::device_path(&w.key, WS, dev_a());
    w.folder
        .write(&json, &crate::crypto::stub(&w.key, &json).unwrap())
        .unwrap();
    w.round(&mut b);
    assert!(b.doc.node(uid(10)).is_some(), "B never saw the close");

    w.update_and_move(&mut b);
    w.rounds(&mut [&mut a, &mut b], 2);
    assert_converged(&[&a.doc, &b.doc]);
    assert!(b.doc.node(uid(10)).is_none());
    assert!(b.doc.node(uid(11)).is_some());
}

/// The folder's backup of a moved device's `.json` file is kept while any
/// device still in the old format is listed there, and the pass offers it
/// for deletion once none is.
#[test]
fn the_folder_backup_is_kept_while_an_old_device_remains() {
    let mut w = World::new();
    let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b()], &[10]);
    let mut a = fleet.remove(0);
    w.update_and_move(&mut a);
    let backup = store::premigration_path(&w.key, WS, dev_a());
    assert!(w.shared(&mut a).stale_backups.is_empty());

    let json = store::device_path(&w.key, WS, dev_b());
    w.folder
        .write(&json, &crate::crypto::stub(&w.key, &json).unwrap())
        .unwrap();
    assert_eq!(w.shared(&mut a).stale_backups, vec![backup]);
}

/// A recorded seed whose operations this document doesn't hold, as after a
/// rebase replayed them, won nothing here, so an import reads no other
/// version for it.
#[test]
fn a_seed_this_document_lacks_reads_no_version_back() {
    let doc = LoroDoc::new();
    doc.set_peer_id(7).unwrap();
    let mut base = base_doc();
    let ws = ws_of(&base);
    base.add_tab(ws, "T", "https://t.example/", uid(10), dev_a(), 5);
    loro_doc::seed(&doc, &base).unwrap();
    loro_doc::register_seed(&doc, 99, 40).unwrap();
    doc.commit();
    let before = doc.oplog_frontiers();
    let vv = doc.oplog_vv();
    assert_eq!(
        crate::migrate::settle_seeds(&doc, &before, &vv, &vv).unwrap(),
        0
    );
    // A seed it holds, against a version that lacks it, has both versions
    // read.
    let mine = doc.oplog_vv().get(&7).copied().unwrap();
    loro_doc::register_seed(&doc, 7, mine).unwrap();
    doc.commit();
    assert_eq!(
        crate::migrate::settle_seeds(&doc, &before, &vv, &loro::VersionVector::new()).unwrap(),
        2
    );
}

const DAY: Timestamp = 24 * 60 * 60 * 1000;

/// Two devices move at once, neither seeing the other's file. The newer of
/// two old-format names wins, though the other's seed outranks it in Loro's
/// order.
#[test]
fn the_newer_old_format_value_wins_when_two_seeds_meet() {
    let mut w = World::new();
    let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b()], &[11, 900]);
    let mut b = fleet.pop().unwrap();
    let mut a = fleet.pop().unwrap();
    // A's tabs stay in its profile until it has moved, so its seed makes
    // many more operations than B's.
    for n in 100..200 {
        w.add_tab(&mut a, n);
    }
    w.profile(&mut a);
    w.hidden = vec![
        store::loro_path(&w.key, WS, dev_a()),
        store::loro_path(&w.key, WS, dev_b()),
    ];
    w.update(&mut a);
    w.profile(&mut a);
    w.profile(&mut a);
    w.rounds(&mut [&mut a], 2);
    w.rename(&mut b, 900, "Renamed on B");
    w.round(&mut b);
    w.update_and_move(&mut b);
    w.hidden.clear();
    w.rounds(&mut [&mut a, &mut b], 2);
    assert_converged(&[&a.doc, &b.doc]);
    assert_eq!(name(&a.doc, 900), Some("Renamed on B"));
    assert!(b.doc.node(uid(150)).is_some());
}

/// A damaged file in the folder holds a move back, and meanwhile the
/// device syncs in the old format with a device still on it.
#[test]
fn a_move_held_back_by_a_damaged_file_syncs_in_the_old_format() {
    let mut w = World::new();
    let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b()], &[10]);
    let mut old = fleet.pop().unwrap();
    let mut a = fleet.pop().unwrap();
    let damaged = store::loro_path(&w.key, WS, dev_c());
    w.folder.write(&damaged, b"damaged").unwrap();
    w.update(&mut a);
    for _ in 0..4 {
        w.profile(&mut a);
        w.shared(&mut a);
        w.profile(&mut a);
    }
    assert!(read_loro(&w.key, &a.profile, dev_a()).old_view.is_some());
    assert!(w.shared(&mut a).merged > 0, "the old format's pass merged");
    w.add_tab(&mut a, 20);
    w.add_tab(&mut old, 21);
    for _ in 0..3 {
        for device in [&mut a, &mut old] {
            w.profile(device);
            w.shared(device);
            w.profile(device);
        }
    }
    for doc in [&a.doc, &old.doc] {
        for n in [10, 20, 21] {
            assert!(doc.node(uid(n)).is_some(), "{n}");
        }
    }
    assert!(read_loro(&w.key, &a.profile, dev_a()).old_view.is_some());
}

fn dev_d() -> DeviceId {
    DeviceId::from_bytes([0xd; 16])
}

/// A and D move first. P closes X on the old format, then moves, so its
/// recorded view lacks X. B, which still holds X, moves seeing neither P's
/// file nor A's since P moved, and D, idle until then, takes in all three
/// and closes X. P and A then trim past D, quiet, without seeing B or D,
/// and B rebases onto their files: its replay adds X again under a peer
/// that is no seed. Returns B and D after B's rebase.
fn b_rebases_onto_a_view_it_lacked(w: &mut World) -> (Device, Device) {
    let mut fleet = old_fleet(w, &[dev_a(), dev_b(), dev_c(), dev_d()], &[11]);
    let mut d = fleet.pop().unwrap();
    let mut p = fleet.pop().unwrap();
    let mut b = fleet.pop().unwrap();
    let mut a = fleet.pop().unwrap();
    w.update_and_move(&mut a);
    w.update_and_move(&mut d);
    w.rounds(&mut [&mut a, &mut d], 2);
    let a_file = store::loro_path(&w.key, WS, dev_a());
    let stale = w.folder.read(&a_file).unwrap();
    w.add_tab(&mut b, 900);
    for n in 100..200 {
        w.add_tab(&mut b, n);
    }
    w.rounds(&mut [&mut b, &mut p], 1);
    assert!(p.doc.node(uid(900)).is_some());
    p.doc.remove(uid(900));
    w.profile(&mut p);
    w.update_and_move(&mut p);
    w.rounds(&mut [&mut p, &mut a], 2);
    w.hidden = vec![
        store::loro_path(&w.key, WS, dev_c()),
        store::device_path(&w.key, WS, dev_c()),
    ];
    w.stale.insert(a_file, stale);
    w.update_and_move(&mut b);
    w.stale.clear();
    w.hidden.clear();
    assert!(b.doc.node(uid(900)).is_some(), "B's seed holds X");
    w.round(&mut d);
    assert!(d.doc.node(uid(900)).is_none(), "P's view closes X on D");
    let d_file = store::loro_path(&w.key, WS, dev_d());
    w.hidden = vec![store::loro_path(&w.key, WS, dev_b()), d_file.clone()];
    w.now += 31 * DAY;
    w.rounds(&mut [&mut p, &mut a], 3);
    w.hidden = vec![d_file];
    w.round(&mut b);
    (b, d)
}

/// A rebase onto a file that records an old view the device lacked closes
/// what that view closes, though importing the file again brings no view.
#[test]
fn a_rebase_onto_an_old_view_it_lacked_closes_what_the_view_closed() {
    let mut w = World::new();
    let (b, ..) = b_rebases_onto_a_view_it_lacked(&mut w);
    assert!(b.doc.node(uid(900)).is_none(), "P's close holds on B");
    assert!(b.doc.node(uid(150)).is_some());
}

/// A device that already holds both views and closed X keeps it closed
/// when the rebased device's file, whose replay added X again, arrives.
#[test]
fn a_rebased_replay_never_reopens_a_tab_a_third_device_closed() {
    let mut w = World::new();
    let (_, mut d) = b_rebases_onto_a_view_it_lacked(&mut w);
    w.hidden = [dev_a(), dev_c()]
        .map(|id| store::loro_path(&w.key, WS, id))
        .to_vec();
    w.round(&mut d);
    assert!(d.doc.node(uid(900)).is_none(), "X stays closed on D");
    assert!(d.doc.node(uid(150)).is_some());
}

#[test]
fn a_stamp_is_read_from_the_values_that_carry_one() {
    use crate::loro_doc::stamp_in;
    let by = format!("\"{}\"", "0a".repeat(16));
    assert_eq!(
        stamp_in(
            "content",
            &format!(r#"{{"content":{{}},"content_at":5,"content_by":{by}}}"#)
        ),
        Some((Some(dev_a()), 5))
    );
    assert_eq!(
        stamp_in("placement", r#"{"placement_at":6}"#),
        Some((None, 6))
    );
    assert_eq!(
        stamp_in("touched", &format!(r#"{{"at":7,"by":{by}}}"#)),
        Some((Some(dev_a()), 7))
    );
    assert_eq!(stamp_in("source", r#"{"at":8}"#), Some((None, 8)));
    assert_eq!(stamp_in("extra", r#"{"extra_at":9}"#), None);
    assert_eq!(stamp_in("content", r#"{"content":{}}"#), None);
}

/// A seed's old-format value that won over an edit made in Loro, in a
/// version that never saw the seed, is taken back, and a later edit made in
/// Loro stands.
#[test]
fn an_import_takes_back_a_seed_value_over_an_edit_made_in_loro() {
    let doc = LoroDoc::new();
    doc.set_peer_id(5).unwrap();
    let mut base = base_doc();
    let ws = ws_of(&base);
    base.add_tab(ws, "T", "https://t.example/", uid(10), dev_a(), 5);
    loro_doc::seed(&doc, &base).unwrap();
    let mut edited = base.clone();
    edited.rename(uid(10), "Renamed in Loro", dev_a(), 9);
    loro_doc::apply_local(&doc, Some(&base), &edited).unwrap();
    let before = doc.oplog_frontiers();
    let vv = doc.oplog_vv();
    let empty = loro::VersionVector::new();

    // Seed 7 carries an old-format rename it took before the edit.
    doc.set_peer_id(7).unwrap();
    let mut old = base.clone();
    old.rename(uid(10), "Renamed while old", dev_b(), 6);
    let seeded = LoroDoc::new();
    loro_doc::seed(&seeded, &old).unwrap();
    let values = loro_doc::held_values(&seeded, uid(10)).unwrap().0;
    loro_doc::write_values(
        &doc,
        uid(10),
        &BTreeMap::from([
            ("content".to_string(), Some(values["content"].clone())),
            ("legacy".to_string(), Some(values["legacy"].clone())),
        ]),
        false,
    )
    .unwrap();
    let end = doc.oplog_vv().get(&7).copied().unwrap();
    loro_doc::register_seed(&doc, 7, end).unwrap();
    doc.commit();
    // What the settling writes is this device's, and an edit it made after
    // the seed stands.
    doc.set_peer_id(9).unwrap();
    let held = loro_doc::to_document(&doc).unwrap();
    let mut recoloured = held.clone();
    recoloured.set_appearance(uid(10), None, Some("9".into()), None, dev_b(), 10);
    loro_doc::apply_local(&doc, Some(&held), &recoloured).unwrap();
    assert_eq!(name_in(&doc, 10), "Renamed while old");

    assert_eq!(
        crate::migrate::settle_seeds(&doc, &before, &vv, &empty).unwrap(),
        2
    );
    assert_eq!(name_in(&doc, 10), "Renamed in Loro");
    let node = loro_doc::to_document(&doc).unwrap().nodes[&uid(10)].clone();
    assert_eq!(node.appearance.emoji.as_deref(), Some("9"));
}

fn name_in(doc: &LoroDoc, n: u128) -> String {
    loro_doc::to_document(doc).unwrap().nodes[&uid(n)]
        .content
        .name
        .clone()
}

/// What an old-format pass changes reads as old-format data: a changed
/// value takes its stamp into `legacy`, and a value edited in Loro keeps
/// the `legacy` stamp that marks it so.
#[test]
fn values_an_old_format_pass_brings_take_their_stamps_into_legacy() {
    let doc = LoroDoc::new();
    let mut base = base_doc();
    let ws = ws_of(&base);
    base.add_tab(ws, "T", "https://t.example/", uid(10), dev_a(), 5);
    loro_doc::seed(&doc, &base).unwrap();
    let seeded = loro_doc::node_meta(&doc, uid(10)).unwrap().unwrap().legacy;

    let mut renamed = base.clone();
    renamed.rename(uid(10), "Renamed in Loro", dev_a(), 7);
    loro_doc::apply_local(&doc, Some(&base), &renamed).unwrap();
    let mut recoloured = renamed.clone();
    recoloured.set_appearance(uid(10), None, Some("B".into()), None, dev_b(), 8);
    loro_doc::absorb_old(&doc, &renamed, &recoloured).unwrap();
    doc.commit();

    let legacy = loro_doc::node_meta(&doc, uid(10)).unwrap().unwrap().legacy;
    assert_eq!(legacy["appearance"], (Some(dev_b()), 8));
    assert_eq!(legacy["content"], seeded["content"]);
    assert_eq!(loro_doc::to_document(&doc).unwrap().nodes, recoloured.nodes);
}

/// The reconcile writes the old format's values under the seed's peer and
/// what this device did in Loro under the next, a tab born in Loro whole.
#[test]
fn the_reconcile_writes_old_values_as_the_seed_and_loro_edits_after_it() {
    use crate::loro_file::OldView;
    let ours = LoroDoc::new();
    let mut base = base_doc();
    let ws = ws_of(&base);
    base.add_tab(ws, "T", "https://t.example/", uid(10), dev_a(), 5);
    loro_doc::seed(&ours, &base).unwrap();
    let mut edited = base.clone();
    edited.rename(uid(10), "Renamed in Loro", dev_a(), 7);
    edited.add_tab(ws, "Born", "https://b.example/", uid(20), dev_a(), 8);
    loro_doc::apply_local(&ours, Some(&base), &edited).unwrap();

    let onto = LoroDoc::new();
    onto.set_peer_id(7).unwrap();
    let view = OldView {
        seen: base.seen.clone(),
        ids: base.nodes.keys().copied().collect(),
    };
    crate::migrate::reconcile(&ours, std::slice::from_ref(&view), &view, &onto, 9).unwrap();
    let nodes = onto.get_map("nodes");
    let editor = |id: u128, key: &str| {
        let map = nodes
            .get(&uid(id).to_string())
            .unwrap()
            .into_container()
            .unwrap()
            .into_map()
            .unwrap();
        map.get_last_editor(key)
    };
    assert_eq!(nodes.get_last_editor(&uid(10).to_string()), Some(7));
    assert_eq!(editor(10, "placement"), Some(7));
    assert_eq!(editor(10, "content"), Some(9));
    assert_eq!(nodes.get_last_editor(&uid(20).to_string()), Some(9));
    assert_eq!(editor(20, "kind"), Some(9));
    assert_eq!(
        loro_doc::seeds(&onto).keys().copied().collect::<Vec<_>>(),
        vec![7]
    );
    assert_eq!(loro_doc::to_document(&onto).unwrap().nodes, edited.nodes);
}

/// A tab this device closed after it moved, which no Loro file holds, is
/// held closed in the reconciled document, where it stood, so a device on
/// an older build that still holds it never brings it back.
#[test]
fn the_reconcile_keeps_a_close_no_loro_file_holds() {
    use crate::loro_file::OldView;
    let ours = LoroDoc::new();
    let mut base = base_doc();
    let ws = ws_of(&base);
    base.add_tab(ws, "T", "https://t.example/", uid(10), dev_a(), 5);
    base.add_tab(ws, "Kept", "https://k.example/", uid(11), dev_a(), 5);
    loro_doc::seed(&ours, &base).unwrap();
    let mut closed = base.clone();
    closed.remove(uid(10));
    loro_doc::apply_local(&ours, Some(&base), &closed).unwrap();

    let onto = LoroDoc::new();
    onto.set_peer_id(7).unwrap();
    let view = OldView {
        seen: base.seen.clone(),
        ids: base.nodes.keys().copied().collect(),
    };
    crate::migrate::reconcile(&ours, std::slice::from_ref(&view), &view, &onto, 9).unwrap();
    assert!(loro_doc::is_closed(&onto, uid(10)));
    let stood = loro_doc::closed_node(&onto, uid(10)).unwrap();
    assert_eq!(stood.placement, base.node(uid(10)).unwrap().placement);
    assert_eq!(loro_doc::to_document(&onto).unwrap().nodes, closed.nodes);
}

/// A tab another Loro device closed, which this device closed too after it
/// moved, keeps that device's close: the reconcile writes nothing to it.
#[test]
fn the_reconcile_leaves_a_close_a_loro_file_holds() {
    use crate::loro_file::OldView;
    let ours = LoroDoc::new();
    let mut base = base_doc();
    let ws = ws_of(&base);
    base.add_tab(ws, "T", "https://t.example/", uid(10), dev_a(), 5);
    loro_doc::seed(&ours, &base).unwrap();
    let mut closed = base.clone();
    closed.remove(uid(10));
    loro_doc::apply_local(&ours, Some(&base), &closed).unwrap();

    let onto = LoroDoc::new();
    onto.set_peer_id(7).unwrap();
    loro_doc::seed(&onto, &base).unwrap();
    loro_doc::close_node(&onto, uid(10)).unwrap();
    onto.commit();
    let view = OldView {
        seen: base.seen.clone(),
        ids: base.nodes.keys().copied().collect(),
    };
    crate::migrate::reconcile(&ours, std::slice::from_ref(&view), &view, &onto, 9).unwrap();
    assert!(loro_doc::is_closed(&onto, uid(10)));
}

/// While a move waits on a file it can't read, every pass over the folder
/// runs the old format's, with no backup taken in between.
#[test]
fn a_waiting_move_syncs_in_the_old_format_on_every_pass() {
    let mut w = World::new();
    let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b()], &[10]);
    let mut old = fleet.pop().unwrap();
    let mut a = fleet.pop().unwrap();
    let damaged = store::loro_path(&w.key, WS, dev_c());
    w.folder.write(&damaged, b"damaged").unwrap();
    w.update(&mut a);
    w.profile(&mut a);
    w.profile(&mut a);
    for n in 0..4 {
        w.add_tab(&mut old, 40 + n);
        w.round(&mut old);
        w.shared(&mut a);
        assert!(a.doc.node(uid(40 + n)).is_some(), "pass {n}");
    }
}

/// A device closes a tab as it moves, backs up its file in the folder, and
/// is started again before the reconcile, which then waits on a file it
/// can't read. Its passes over the folder run the old format's with the
/// watermarks its move recorded, so the tab its own file in the folder
/// still holds stays closed.
#[test]
fn a_waiting_move_started_again_keeps_a_close_it_made_as_it_moved() {
    let mut w = World::new();
    let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b()], &[10]);
    let mut a = fleet.remove(0);
    w.update(&mut a);
    w.profile(&mut a);
    a.doc.remove(uid(10));
    w.profile(&mut a);
    w.shared(&mut a);
    assert!(a.doc.node(uid(10)).is_none());
    w.update(&mut a);
    let damaged = store::loro_path(&w.key, WS, dev_c());
    w.folder.write(&damaged, b"damaged").unwrap();
    w.profile(&mut a);
    w.shared(&mut a);
    assert!(a.doc.node(uid(10)).is_none(), "the close holds");
    assert!(read_loro(&w.key, &a.profile, dev_a()).old_view.is_some());
}

/// Three devices rename one tab while still old, oldest first, and move
/// unseen by each other. Two meet first, then the newest's file arrives at
/// one and later at the other. The newest name wins everywhere, whatever
/// peers the sessions draw.
#[test]
fn the_newest_of_three_old_names_wins() {
    for peers in 0..12 {
        for b_meets_a_first in [true, false] {
            let mut w = World::new();
            w.peers = peers * 7919;
            let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b(), dev_c()], &[10]);
            let mut c = fleet.pop().unwrap();
            let mut b = fleet.pop().unwrap();
            let mut a = fleet.pop().unwrap();
            for (device, name) in [
                (&mut c, "C oldest"),
                (&mut a, "A middle"),
                (&mut b, "B newest"),
            ] {
                w.rename(device, 10, name);
                w.profile(device);
            }
            w.hidden = [dev_a(), dev_b(), dev_c()]
                .map(|id| store::loro_path(&w.key, WS, id))
                .to_vec();
            for device in [&mut c, &mut a, &mut b] {
                w.update_and_move(device);
            }
            // B's `.json` file holds its rename too, and the bridge would
            // take it.
            w.hidden = vec![
                store::loro_path(&w.key, WS, dev_b()),
                store::device_path(&w.key, WS, dev_b()),
            ];
            w.rounds(&mut [&mut c, &mut a], 2);
            assert_eq!(name(&a.doc, 10), Some("A middle"));
            w.hidden.clear();
            if b_meets_a_first {
                w.rounds(&mut [&mut a, &mut b, &mut c], 2);
            } else {
                w.rounds(&mut [&mut c, &mut b, &mut a], 2);
            }
            for doc in [&a.doc, &b.doc, &c.doc] {
                assert_eq!(name(doc, 10), Some("B newest"), "{peers} {b_meets_a_first}");
            }
        }
    }
}

/// B closes a tab while still old, after A moved, and moves itself; neither
/// saw the other's Loro file until both had. B's close travels in the old
/// view its document records, and holds on both.
#[test]
fn a_close_made_while_old_holds_when_both_move_unseen() {
    let mut w = World::new();
    let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b()], &[10, 11]);
    let mut b = fleet.pop().unwrap();
    let mut a = fleet.pop().unwrap();
    w.hidden = [dev_a(), dev_b()]
        .map(|id| store::loro_path(&w.key, WS, id))
        .to_vec();
    w.update_and_move(&mut a);
    b.doc.remove(uid(10));
    w.round(&mut b);
    w.update_and_move(&mut b);
    w.hidden.clear();
    w.rounds(&mut [&mut a, &mut b], 2);
    assert_converged(&[&a.doc, &b.doc]);
    assert!(a.doc.node(uid(10)).is_none(), "B's close holds");
    assert!(a.doc.node(uid(11)).is_some());
    let loro = a.copies.loro.as_ref().unwrap().doc();
    let seeds = loro_doc::seeds(loro);
    assert_eq!(
        loro_doc::views(loro)
            .keys()
            .filter(|peer| seeds.contains_key(peer))
            .count(),
        2,
        "each move records its old view beside its seed"
    );
}

/// The reconcile carries no old-format value over a newer old-format one,
/// nor over an edit made in Loro, whatever the edit's stamp says.
#[test]
fn the_reconcile_keeps_a_newer_old_value_and_an_edit_made_in_loro() {
    use crate::loro_file::OldView;
    let mut base = base_doc();
    let ws = ws_of(&base);
    base.add_tab(ws, "T10", "https://10.example/", uid(10), dev_a(), 5);
    base.add_tab(ws, "T11", "https://11.example/", uid(11), dev_a(), 5);
    let ours = LoroDoc::new();
    let mut held = base.clone();
    held.rename(uid(11), "Ours, newer than the edit's stamp", dev_a(), 50);
    loro_doc::seed(&ours, &held).unwrap();

    let onto = LoroDoc::new();
    let mut theirs = base.clone();
    theirs.rename(uid(10), "Theirs, newer while old", dev_b(), 60);
    loro_doc::seed(&onto, &theirs).unwrap();
    let mut edited = theirs.clone();
    edited.rename(uid(11), "Theirs, edited in Loro", dev_b(), 1);
    loro_doc::apply_local(&onto, Some(&theirs), &edited).unwrap();

    onto.set_peer_id(7).unwrap();
    let view = OldView {
        seen: held.seen.clone(),
        ids: held.nodes.keys().copied().collect(),
    };
    crate::migrate::reconcile(&ours, std::slice::from_ref(&view), &view, &onto, 9).unwrap();
    assert_eq!(name_in(&onto, 10), "Theirs, newer while old");
    assert_eq!(name_in(&onto, 11), "Theirs, edited in Loro");
}

#[path = "bridge_tests.rs"]
mod bridge_tests;

/// A moves while C, born in Loro, is quiet for over a month, so A trims
/// past C's file, then C opens a tab and A starts again before it meets
/// the folder. The two files import into a fresh document in one order
/// only, and the move takes them in that order.
#[test]
fn a_move_takes_in_files_trimmed_at_different_versions() {
    fn whole(w: &mut World, device: &mut Device) {
        w.profile(device);
        w.shared(device);
        w.profile(device);
    }
    let mut w = World::new();
    let mut a = w.old(dev_a());
    let mut b = w.old(dev_b());
    let mut c = w.old(dev_c());
    w.update(&mut c);
    for device in [&mut a, &mut b, &mut c] {
        w.profile(device);
    }
    w.shared(&mut a);
    w.profile(&mut a);
    w.update(&mut a);
    w.profile(&mut a);
    whole(&mut w, &mut a);
    w.shared(&mut a);
    whole(&mut w, &mut c);
    w.now += 40 * DAY;
    w.add_tab(&mut c, 10);
    w.update(&mut a);
    w.profile(&mut a);
    w.now += 80 * DAY;
    whole(&mut w, &mut c);
    w.profile(&mut b);
    w.update(&mut b);
    for _ in 0..6 {
        for device in [&mut a, &mut b, &mut c] {
            whole(&mut w, device);
        }
    }
    for device in [&a, &b, &c] {
        assert!(device.doc.node(uid(10)).is_some());
    }
}

/// A device installed again under its kept id takes its earlier tabs back
/// from its file in the folder, as the old format does, then moves: the
/// move's profile pass reads the profile's file as this device's own, and
/// the tabs stay.
#[test]
fn a_reinstalled_device_keeps_what_it_took_back_when_it_moves() {
    let mut w = World::new();
    let mut a = old_fleet(&mut w, &[dev_a()], &[10]).remove(0);
    a.profile = MemoryStore::new();
    a.doc = Document::new();
    a.copies = FileCopies::default();
    w.profile(&mut a);
    w.update(&mut a);
    w.profile(&mut a);
    w.shared(&mut a);
    assert!(a.doc.node(uid(10)).is_some(), "taken back from the folder");
    w.rounds(&mut [&mut a], 3);
    assert!(a.doc.node(uid(10)).is_some());
}

/// A device whose clock ran far ahead writes its `.json` file with that
/// time, then its clock is put right and it updates, and opens a tab while
/// its move waits for its first exchange. The file the move began from
/// says nothing of what the device wrote after it, whatever its time
/// says, and closes none of it.
#[test]
fn the_file_a_move_began_from_closes_nothing_written_after_it() {
    let mut w = World::new();
    let mut a = old_fleet(&mut w, &[dev_a()], &[10]).remove(0);
    let right = w.now;
    w.now += 1_000 * DAY;
    w.add_tab(&mut a, 11);
    w.round(&mut a);
    w.now = right + 10_000;
    w.profile(&mut a);
    w.update(&mut a);
    w.profile(&mut a);
    w.add_tab(&mut a, 12);
    w.rounds(&mut [&mut a], 3);
    for n in [10, 11, 12] {
        assert!(a.doc.node(uid(n)).is_some(), "{n}");
    }
}

/// As above, with a second device that moves later. Device A's `.json`
/// file the move began from carries its fast clock's watermark, which
/// covers the tab A opens after it, and B reads that file once it moves:
/// the file closes nothing on B either.
#[test]
fn another_devices_file_its_move_began_from_closes_nothing_written_after_it() {
    let mut w = World::new();
    let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b()], &[10]);
    let mut b = fleet.pop().unwrap();
    let mut a = fleet.pop().unwrap();
    let right = w.now;
    w.now += 1_000 * DAY;
    w.add_tab(&mut a, 11);
    w.round(&mut a);
    w.now = right + 10_000;
    w.round(&mut a);
    w.update(&mut a);
    w.profile(&mut a);
    w.add_tab(&mut a, 12);
    w.profile(&mut a);
    w.update(&mut b);
    w.profile(&mut b);
    w.rounds(&mut [&mut a, &mut b], 3);
    for device in [&a, &b] {
        for n in [10, 11, 12] {
            assert!(device.doc.node(uid(n)).is_some(), "{n}");
        }
    }
}

/// While a move waits, the folder's pass with the device's first time
/// reading runs the old format's, and pulls back the stamps this device
/// took ahead of it, so an old device never weighs a tab by them.
#[test]
fn a_waiting_move_pulls_back_stamps_with_the_first_time_reading() {
    let mut w = World::new();
    let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b()], &[10]);
    let mut old = fleet.pop().unwrap();
    let mut a = fleet.pop().unwrap();
    let damaged = store::loro_path(&w.key, WS, dev_c());
    w.folder.write(&damaged, b"damaged").unwrap();
    w.update(&mut a);
    w.profile(&mut a);
    w.profile(&mut a);
    let ahead = w.now + 3_600_000;
    let ws = ws_of(&a.doc);
    a.doc
        .add_tab(ws, "T", "https://t.example/", uid(11), dev_a(), ahead);
    let now = w.tick();
    a.copies.set_timer_now(Some(now));
    sync_remembering(
        &w.folder,
        &w.key,
        a.id,
        WS,
        &mut a.doc,
        now,
        Target::Shared,
        Some(now),
        &mut a.copies,
    )
    .unwrap();
    assert!(a.copies.loro.is_some(), "the move waits");
    w.round(&mut old);
    assert!(old.doc.node(uid(11)).unwrap().content_at <= now);
}

/// Whether the Loro document of `device` holds an old-format mark.
fn marked(device: &Device) -> bool {
    let state = device.copies.loro.as_ref().unwrap();
    loro_doc::marked_writers(state.doc()).is_some()
}

/// The marks that say which values came from old-format files go once every
/// device has moved, and what they decided stays.
#[test]
fn old_format_marks_go_once_every_old_device_has_moved() {
    let mut w = World::new();
    // The third device wrote the base document's stamps.
    let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b(), test_device()], &[10]);
    let mut c = fleet.pop().unwrap();
    let mut b = fleet.pop().unwrap();
    let mut a = fleet.pop().unwrap();
    w.update_and_move(&mut a);
    w.update_and_move(&mut c);
    w.rename(&mut b, 10, "B's name");
    w.round(&mut b);
    w.rounds(&mut [&mut a, &mut c], 2);
    assert!(marked(&a), "an old device is listed");
    w.update_and_move(&mut b);
    w.rounds(&mut [&mut a, &mut b, &mut c], 3);
    for device in [&a, &b, &c] {
        assert!(!marked(device));
        assert_eq!(name(&device.doc, 10), Some("B's name"));
    }
    assert_converged(&[&a.doc, &b.doc, &c.doc]);
}

/// While the folder lists a device still in the old format, every mark
/// stays.
#[test]
fn old_format_marks_stay_while_an_old_device_is_listed() {
    let mut w = World::new();
    let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b()], &[10]);
    let mut b = fleet.pop().unwrap();
    let mut a = fleet.pop().unwrap();
    w.update_and_move(&mut a);
    w.rename(&mut b, 10, "B's name");
    w.round(&mut b);
    w.now += 100 * DAY;
    w.rounds(&mut [&mut a, &mut b], 3);
    assert!(stubbed(&w, &a), "only the old device's file holds them");
    assert!(marked(&a));
}

/// Whether `device`'s own `.json` file in the folder is the stub.
fn stubbed(w: &World, device: &Device) -> bool {
    let json = w
        .folder
        .read(&store::device_path(&w.key, WS, device.id))
        .unwrap();
    crate::crypto::is_loro_format(&json)
}

/// A device born in Loro leaves the stub at its `.json` path in the folder,
/// as a device that moved does, so the shipped release says a newer Sval
/// wrote there. The stub is a pass's one write, after the `.loro` file.
#[test]
fn a_device_born_in_loro_leaves_the_stub() {
    let mut w = World::new();
    let mut c = w.old(dev_c());
    w.update(&mut c);
    let now = w.tick();
    c.doc.add_workspace("Born", None, uid(9), c.id, now);
    w.add_tab(&mut c, 10);
    let json = store::device_path(&w.key, WS, c.id);
    let loro = store::loro_path(&w.key, WS, c.id);
    w.round(&mut c);
    assert!(
        w.folder.read(&loro).is_ok(),
        "the `.loro` file goes out first"
    );
    assert!(w.folder.read(&json).is_err());
    let published = w.folder.read(&loro).unwrap();
    w.round(&mut c);
    assert!(stubbed(&w, &c));
    assert_eq!(
        w.folder.read(&loro).unwrap(),
        published,
        "in a pass of its own"
    );
    assert!(
        c.profile.read(&json).is_err(),
        "the profile holds no `.json` file"
    );
    w.rounds(&mut [&mut c], 2);
    assert!(c.doc.node(uid(10)).is_some());
}

/// Every mark stays while this device's own `.json` file in the folder is
/// still in the old format, though every device has moved: the stub goes
/// out first.
#[test]
fn old_format_marks_stay_until_this_devices_own_stub_is_out() {
    let mut w = World::new();
    // The third device wrote the base document's stamps.
    let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b(), test_device()], &[10]);
    let mut c = fleet.pop().unwrap();
    let mut b = fleet.pop().unwrap();
    let mut a = fleet.pop().unwrap();
    w.update_and_move(&mut a);
    w.update_and_move(&mut c);
    w.rename(&mut b, 10, "B's name");
    w.round(&mut b);
    w.rounds(&mut [&mut a, &mut c], 2);
    w.update_and_move(&mut b);
    w.rounds(&mut [&mut b, &mut c], 3);
    assert!(
        stubbed(&w, &b) && stubbed(&w, &c),
        "no other device's file is in the old format"
    );
    let json = store::device_path(&w.key, WS, a.id);
    let before = w
        .folder
        .read(&store::premigration_path(&w.key, WS, a.id))
        .unwrap();
    w.folder.write(&json, &before).unwrap();
    w.shared(&mut a);
    assert!(marked(&a), "the marks wait for this device's stub");
    w.rounds(&mut [&mut a], 2);
    assert!(stubbed(&w, &a));
    assert!(!marked(&a), "and go once it is out");
}

/// A device whose marks Loro holds and whose file the folder no longer
/// lists may bring it back, so its marks stay.
#[test]
fn old_format_marks_stay_for_a_device_with_no_file() {
    let mut w = World::new();
    let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b(), dev_c()], &[10]);
    let mut c = fleet.pop().unwrap();
    let mut b = fleet.pop().unwrap();
    let mut a = fleet.pop().unwrap();
    w.update_and_move(&mut a);
    w.rename(&mut c, 10, "C's name");
    w.round(&mut c);
    w.rounds(&mut [&mut a], 2);
    w.folder.remove(&store::device_path(&w.key, WS, dev_c()));
    w.update_and_move(&mut b);
    w.now += 100 * DAY;
    w.rounds(&mut [&mut a, &mut b], 3);
    for device in [&a, &b] {
        assert!(marked(device));
        assert_eq!(name(&device.doc, 10), Some("C's name"));
    }
}

/// A tab opened and closed in Loro before the reconcile is in no file the
/// reconcile reads. The reconcile records its close, so a start from the
/// profile it never kept, which holds the tab and reconciles again, closes
/// it there too.
#[test]
fn the_reconcile_records_a_close_no_file_holds() {
    let mut w = World::new();
    let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b()], &[10]);
    let mut a = fleet.remove(0);
    w.update(&mut a);
    w.profile(&mut a);
    w.profile(&mut a);
    w.add_tab(&mut a, 20);
    w.round(&mut a);
    a.doc.remove(uid(20));
    w.shared(&mut a);
    assert!(
        read_loro(&w.key, &a.profile, dev_a()).old_view.is_some(),
        "the profile never kept the reconcile"
    );
    w.update(&mut a);
    w.rounds(&mut [&mut a], 2);
    assert!(a.doc.node(uid(20)).is_none());
}
