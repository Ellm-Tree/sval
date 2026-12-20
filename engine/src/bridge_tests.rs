// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! The bridge: devices that moved to Loro take in what devices still in the
//! old format write, and leave the stub at their own `.json` path.

use std::collections::BTreeMap;

use loro::LoroDoc;

use super::*;
use crate::bridge::absorb;
use crate::loro_doc::Legacy;
use crate::loro_file::OldView;
use crate::types::Source;

fn dev_d() -> DeviceId {
    DeviceId::from_bytes([0xd; 16])
}

/// [`base_doc`] with tab 10, opened by B at `at`.
fn with_tab(at: Timestamp) -> Document {
    let mut doc = base_doc();
    let ws = ws_of(&doc);
    doc.add_tab(ws, "T10", "https://10.example/", uid(10), dev_b(), at);
    doc
}

fn renamed(doc: &Document, to: &str, by: DeviceId, at: Timestamp) -> Document {
    let mut doc = doc.clone();
    doc.rename(uid(10), to, by, at);
    doc
}

fn name_in_loro(loro: &LoroDoc) -> String {
    loro_doc::to_document(loro).unwrap().nodes[&uid(10)]
        .content
        .name
        .clone()
}

fn absorbed(loro: &LoroDoc, old: &Document) -> usize {
    let written = absorb(loro, old, &[]).unwrap();
    loro.commit();
    written
}

fn stamps_of(doc: &Document, id: NodeId) -> Legacy {
    loro_doc::legacy_stamps(doc.node(id).unwrap())
        .into_iter()
        .map(|(name, stamp)| (name.to_string(), stamp))
        .collect()
}

#[test]
fn a_tab_loro_never_held_is_added_with_its_old_stamps() {
    let loro = LoroDoc::new();
    let old = with_tab(5);
    assert_eq!(absorbed(&loro, &old), 2, "the workspace and the tab");
    let meta = loro_doc::node_meta(&loro, uid(10)).unwrap().unwrap();
    assert!(!meta.native, "the bridge never marks a node native");
    assert_eq!(meta.legacy, stamps_of(&old, uid(10)));
    let (values, _) = loro_doc::held_values(&loro, uid(10)).unwrap();
    assert!(loro_doc::holds_as_old(
        &loro,
        uid(10),
        "content",
        &values["content"]
    ));
    assert_eq!(loro_doc::to_document(&loro).unwrap().nodes, old.nodes);
}

#[test]
fn absorbing_a_file_again_writes_nothing() {
    let loro = LoroDoc::new();
    let old = renamed(&with_tab(5), "Renamed", dev_b(), 9);
    absorbed(&loro, &old);
    let vv = loro.oplog_vv();
    assert_eq!(absorbed(&loro, &old), 0);
    assert_eq!(loro.oplog_vv(), vv);
}

#[test]
fn a_tab_closed_in_loro_takes_nothing_from_an_old_file() {
    let loro = LoroDoc::new();
    let old = with_tab(5);
    absorbed(&loro, &old);
    loro_doc::close_node(&loro, uid(10)).unwrap();
    loro.commit();
    let later = renamed(&old, "Renamed on an old device", dev_b(), 50);
    assert_eq!(absorbed(&loro, &later), 0);
    assert!(loro_doc::is_closed(&loro, uid(10)));
}

#[test]
fn a_group_is_set_only_by_a_newer_old_stamp() {
    let loro = LoroDoc::new();
    let old = with_tab(5);
    absorbed(&loro, &renamed(&old, "Newer", dev_b(), 9));
    assert_eq!(absorbed(&loro, &renamed(&old, "Older", dev_c(), 7)), 0);
    assert_eq!(name_in_loro(&loro), "Newer");
    let legacy = |loro: &LoroDoc| loro_doc::node_meta(loro, uid(10)).unwrap().unwrap().legacy;
    assert_eq!(legacy(&loro)["content"], (Some(dev_b()), 9));

    assert_eq!(absorbed(&loro, &renamed(&old, "Newest", dev_c(), 12)), 1);
    assert_eq!(name_in_loro(&loro), "Newest");
    assert_eq!(legacy(&loro)["content"], (Some(dev_c()), 12));
    let (values, _) = loro_doc::held_values(&loro, uid(10)).unwrap();
    assert!(loro_doc::holds_as_old(
        &loro,
        uid(10),
        "content",
        &values["content"]
    ));
}

#[test]
fn of_two_old_values_stamped_alike_the_greater_text_wins() {
    let loro = LoroDoc::new();
    let old = with_tab(5);
    absorbed(&loro, &renamed(&old, "A", dev_b(), 9));
    assert_eq!(absorbed(&loro, &renamed(&old, "B", dev_b(), 9)), 1);
    assert_eq!(absorbed(&loro, &renamed(&old, "A", dev_b(), 9)), 0);
    assert_eq!(name_in_loro(&loro), "B");
}

#[test]
fn a_value_edited_in_loro_stands_against_any_old_file() {
    let loro = LoroDoc::new();
    let old = with_tab(5);
    absorbed(&loro, &old);
    let edited = renamed(&old, "Renamed in Loro", dev_a(), 6);
    loro_doc::apply_local(&loro, Some(&old), &edited).unwrap();
    let later = renamed(&old, "Renamed on an old device", dev_b(), 50);
    assert_eq!(absorbed(&loro, &later), 0);
    assert_eq!(name_in_loro(&loro), "Renamed in Loro");
}

/// A tab born in Loro takes no old-format stamp from an old file that holds
/// it, so no old view's absence rule can close it, whatever clock stamped
/// the file.
#[test]
fn a_tab_born_in_loro_takes_no_stamp_from_an_old_file() {
    let loro = LoroDoc::new();
    let born = with_tab(5);
    loro_doc::apply_local(&loro, None, &born).unwrap();
    assert_eq!(absorbed(&loro, &born), 0);
    assert!(
        loro_doc::node_meta(&loro, uid(10))
            .unwrap()
            .unwrap()
            .legacy
            .is_empty()
    );
    let view = OldView {
        seen: BTreeMap::from([(dev_b(), 1_000)]),
        ids: Default::default(),
    };
    crate::migrate::apply_views(&loro, [&view]).unwrap();
    assert_eq!(name_in_loro(&loro), "T10");
}

fn source(at: Timestamp) -> Source {
    serde_json::from_value(serde_json::json!({
        "at": at,
        "by": dev_b(),
        "service": "rss",
        "host": "feed.example",
        "query": "",
        "every_minutes": 30,
    }))
    .unwrap()
}

#[test]
fn a_value_removed_in_loro_stays_removed_and_one_never_held_is_added() {
    let loro = LoroDoc::new();
    let old = with_tab(5);
    absorbed(&loro, &old);
    let mut sourced = old.clone();
    sourced.node_mut(uid(10)).unwrap().source = Some(source(6));
    assert_eq!(absorbed(&loro, &sourced), 1, "a value Loro never held");
    let held = |loro: &LoroDoc| loro_doc::to_document(loro).unwrap().nodes[&uid(10)].clone();
    assert_eq!(held(&loro).source, Some(source(6)));

    let current = loro_doc::to_document(&loro).unwrap();
    let mut removed = current.clone();
    removed.node_mut(uid(10)).unwrap().source = None;
    loro_doc::apply_local(&loro, Some(&current), &removed).unwrap();
    assert_eq!(absorbed(&loro, &sourced), 0);
    assert_eq!(held(&loro).source, None);
}

/// A `legacy` value that lost a concurrent write to another device's,
/// which lacked this value's stamp, is put right by the next absorb.
#[test]
fn an_absorb_puts_right_a_legacy_value_that_lost_a_concurrent_write() {
    let loro = LoroDoc::new();
    let old = renamed(&with_tab(5), "Renamed", dev_b(), 9);
    absorbed(&loro, &old);
    let mut stale = stamps_of(&old, uid(10));
    stale.insert("content".to_string(), (Some(dev_b()), 5));
    loro_doc::write_values(
        &loro,
        uid(10),
        &BTreeMap::from([(
            "legacy".to_string(),
            Some(serde_json::to_string(&stale).unwrap()),
        )]),
        false,
    )
    .unwrap();
    loro.commit();
    assert_eq!(absorbed(&loro, &old), 1);
    let meta = loro_doc::node_meta(&loro, uid(10)).unwrap().unwrap();
    assert_eq!(meta.legacy, stamps_of(&old, uid(10)));
}

#[test]
fn a_tab_an_old_view_closed_is_not_added() {
    let old = with_tab(5);
    let closing = OldView {
        seen: BTreeMap::from([(dev_a(), 10), (dev_b(), 10)]),
        ids: base_doc().nodes.keys().copied().collect(),
    };
    let unaware = OldView {
        seen: BTreeMap::from([(dev_a(), 10), (dev_b(), 4)]),
        ..closing.clone()
    };
    let loro = LoroDoc::new();
    absorb(&loro, &old, &[unaware.clone(), closing]).unwrap();
    loro.commit();
    let held = loro_doc::to_document(&loro).unwrap();
    assert!(held.node(uid(10)).is_none(), "the view's close holds");
    assert!(
        !loro_doc::is_closed(&loro, uid(10)),
        "and Loro never held it"
    );
    assert!(held.node(ws_of(&old)).is_some());

    let loro = LoroDoc::new();
    absorb(&loro, &old, &[unaware]).unwrap();
    loro.commit();
    assert!(
        loro_doc::to_document(&loro)
            .unwrap()
            .node(uid(10))
            .is_some()
    );
}

// A pass over the folder.

/// A moved, with B and C left in the old format, all holding tabs 10 and
/// 11, which A opened.
fn one_moved(w: &mut World) -> (Device, Device, Device) {
    let ids = [dev_a(), dev_b(), dev_c()];
    let mut fleet = old_fleet(w, &ids, &[10, 11]);
    let c = fleet.pop().unwrap();
    let b = fleet.pop().unwrap();
    let mut a = fleet.pop().unwrap();
    w.update_and_move(&mut a);
    (a, b, c)
}

#[test]
fn an_old_device_close_reaches_a_moved_device() {
    let mut w = World::new();
    let (mut a, _, mut c) = one_moved(&mut w);
    w.add_tab(&mut a, 20);
    w.round(&mut a);
    c.doc.remove(uid(10));
    w.round(&mut c);
    w.round(&mut a);
    assert!(a.doc.node(uid(10)).is_none(), "C's close reaches A");
    assert!(a.doc.node(uid(11)).is_some());
    assert!(a.doc.node(uid(20)).is_some(), "a tab born in Loro stays");
}

#[test]
fn an_old_device_tab_and_rename_reach_a_moved_device() {
    let mut w = World::new();
    let (mut a, _, mut c) = one_moved(&mut w);
    w.add_tab(&mut c, 30);
    w.rename(&mut c, 11, "Renamed on C");
    w.round(&mut c);
    w.round(&mut a);
    assert!(a.doc.node(uid(30)).is_some());
    assert_eq!(name(&a.doc, 11), Some("Renamed on C"));
    let loro = a.copies.loro.as_ref().unwrap().doc();
    assert!(!loro_doc::node_meta(loro, uid(30)).unwrap().unwrap().native);
}

#[test]
fn a_restored_tab_stays_open_when_an_old_file_lacks_it() {
    let mut w = World::new();
    let (mut a, _, mut c) = one_moved(&mut w);
    a.doc.remove(uid(11));
    w.round(&mut a);
    w.add_tab(&mut a, 11);
    w.round(&mut a);
    c.doc.remove(uid(11));
    w.round(&mut c);
    w.rounds(&mut [&mut a], 2);
    assert!(a.doc.node(uid(11)).is_some(), "the restore stands");
}

/// A tab A opened before it moved, which C later closes. C's watermark for
/// A covers it only through the old view A's document records, since A's
/// `.json` file is a stub by then.
#[test]
fn a_watermark_for_a_moved_device_is_vouched_for_by_its_recorded_view() {
    let mut w = World::new();
    let (mut a, _, mut c) = one_moved(&mut w);
    w.rounds(&mut [&mut a], 2);
    assert!(crate::crypto::is_loro_format(
        &w.folder
            .read(&store::device_path(&w.key, WS, dev_a()))
            .unwrap()
    ));
    c.doc.remove(uid(10));
    w.round(&mut c);
    w.round(&mut a);
    assert!(a.doc.node(uid(10)).is_none());
}

/// An old file whose watermark for B is later than any write of B's the
/// folder shows closes nothing B wrote.
#[test]
fn an_old_file_claiming_more_than_any_write_closes_nothing() {
    let mut w = World::new();
    let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b(), dev_c()], &[]);
    let mut c = fleet.pop().unwrap();
    let mut b = fleet.pop().unwrap();
    let mut a = fleet.pop().unwrap();
    w.add_tab(&mut b, 10);
    w.rounds(&mut [&mut b, &mut a], 2);
    w.update_and_move(&mut a);
    w.rounds(&mut [&mut a], 2);
    assert!(a.doc.node(uid(10)).is_some());

    // C never took the tab in, and its file claims to have seen B far past
    // it.
    let path = store::device_path(&w.key, WS, dev_c());
    assert!(c.doc.node(uid(10)).is_none());
    c.doc.seen.insert(dev_b(), w.now + 1_000_000);
    c.doc.stamp_write(dev_c(), w.now);
    let (_, sealed) = store::seal_document(&w.key, &path, &c.doc).unwrap();
    w.folder.write(&path, &sealed).unwrap();
    w.round(&mut a);
    assert!(a.doc.node(uid(10)).is_some(), "the claim closes nothing");
}

/// An old file's watermarks hold however far behind the reading device's
/// clock is, so a device in Loro whose clock is years slow takes an old
/// device's close in as one with a right clock does.
#[test]
fn an_old_files_watermarks_hold_on_a_device_whose_clock_is_behind() {
    let key = test_key();
    let folder = MemoryStore::new();
    let at = 1_800_000_000_000;
    let mut old = base_doc();
    old.seen.insert(dev_b(), at);
    old.stamp_write(dev_c(), at + 1);
    let path = store::device_path(&key, WS, dev_c());
    let (_, sealed) = store::seal_document(&key, &path, &old).unwrap();
    folder.write(&path, &sealed).unwrap();
    let vouched = BTreeMap::from([(dev_b(), at)]);
    let files = crate::sync::old_peers(
        &folder,
        &key,
        dev_a(),
        WS,
        &vouched,
        &mut FileCopies::default(),
        &mut SyncReport::default(),
    )
    .unwrap();
    assert_eq!(files[0].seen.get(&dev_b()), Some(&at));
}

/// B takes in a tab an old device opened and closes it in Loro while A,
/// which has not seen B's file, takes it in too, after many edits of its
/// own, so its add outranks the close in Loro's order.
#[test]
fn a_tab_closed_in_loro_stays_closed_when_another_device_adds_it_unseen() {
    let mut w = World::new();
    let (mut a, mut b, mut c) = one_moved(&mut w);
    w.update_and_move(&mut b);
    w.rounds(&mut [&mut a, &mut b], 2);
    w.add_tab(&mut c, 20);
    w.round(&mut c);
    w.hidden = vec![store::loro_path(&w.key, WS, dev_a())];
    w.round(&mut b);
    assert!(b.doc.node(uid(20)).is_some());
    b.doc.remove(uid(20));
    w.round(&mut b);
    w.hidden = vec![store::loro_path(&w.key, WS, dev_b())];
    for n in 100..150 {
        w.add_tab(&mut a, n);
    }
    w.round(&mut a);
    assert!(a.doc.node(uid(20)).is_some());
    w.hidden.clear();
    w.rounds(&mut [&mut a, &mut b, &mut c], 2);
    assert_converged(&[&a.doc, &b.doc]);
    assert!(a.doc.node(uid(20)).is_none(), "the close holds");
    let loro = a.copies.loro.as_ref().unwrap().doc();
    assert!(loro_doc::seeds(loro).len() > 2, "each bridge is a seed");
}

/// B closes tab 20 while old, then moves, and its `.json` file is a stub
/// before C, offline until then, comes back still holding the tab.
#[test]
fn a_close_made_before_moving_holds_against_an_offline_old_device() {
    let mut w = World::new();
    let (mut a, mut b, mut c) = one_moved(&mut w);
    w.add_tab(&mut c, 20);
    w.rounds(&mut [&mut c, &mut b], 2);
    assert!(b.doc.node(uid(20)).is_some());
    b.doc.remove(uid(20));
    w.round(&mut b);
    w.update_and_move(&mut b);
    w.round(&mut b);
    assert!(crate::crypto::is_loro_format(
        &w.folder
            .read(&store::device_path(&w.key, WS, dev_b()))
            .unwrap()
    ));
    assert!(b.doc.node(uid(20)).is_none(), "C's file is read");
    w.rounds(&mut [&mut a, &mut b], 2);
    for device in [&a, &b] {
        assert!(device.doc.node(uid(20)).is_none());
    }
    w.round(&mut c);
    w.rounds(&mut [&mut a, &mut b], 2);
    for device in [&a, &b] {
        assert!(device.doc.node(uid(20)).is_none());
    }
}

#[test]
fn two_moved_devices_take_in_one_change_alike_and_then_write_nothing() {
    let mut w = World::new();
    let (mut a, mut b, mut c) = one_moved(&mut w);
    w.update_and_move(&mut b);
    w.rounds(&mut [&mut a, &mut b], 2);
    w.rename(&mut c, 10, "Renamed on C");
    w.add_tab(&mut c, 20);
    w.round(&mut c);
    w.hidden = vec![store::loro_path(&w.key, WS, dev_b())];
    w.round(&mut a);
    w.hidden = vec![store::loro_path(&w.key, WS, dev_a())];
    w.round(&mut b);
    w.hidden.clear();
    w.rounds(&mut [&mut a, &mut b], 3);
    assert_converged(&[&a.doc, &b.doc]);
    assert_eq!(name(&a.doc, 10), Some("Renamed on C"));
    assert!(a.doc.node(uid(20)).is_some());
    let before = files(&w.folder);
    w.rounds(&mut [&mut a, &mut b], 2);
    assert_eq!(files(&w.folder), before, "an idle pass writes nothing");
}

#[test]
fn the_stub_waits_for_the_loro_file_and_the_backup() {
    let w = World::new();
    let key = &w.key;
    let store = MemoryStore::new();
    let json = store::device_path(key, WS, dev_a());
    let loro = store::loro_path(key, WS, dev_a());
    let backup = store::premigration_path(key, WS, dev_a());
    let step = || crate::migrate::stub_step(&store, key, WS, dev_a()).unwrap();
    let (_, sealed) = store::seal_document(key, &json, &base_doc()).unwrap();
    store.write(&json, &sealed).unwrap();
    assert_eq!(step(), None, "no Loro file yet");

    store.write(&loro, b"a Loro file").unwrap();
    assert_eq!(step(), Some((backup.clone(), sealed.clone())), "the backup");
    store.write(&backup, b"another copy").unwrap();
    assert_eq!(step(), Some((backup.clone(), sealed.clone())), "retaken");
    store.write(&backup, &sealed).unwrap();
    let (path, stub) = step().unwrap();
    assert_eq!(path, json);
    let opened = crate::crypto::open_format(key, json.as_bytes(), &stub).unwrap();
    assert_eq!(opened, (crate::crypto::Format::Loro, Vec::new()));

    store.write(&json, &stub).unwrap();
    assert_eq!(step(), None, "a stub is in place");
    let bare = MemoryStore::new();
    bare.write(&loro, b"a Loro file").unwrap();
    assert_eq!(
        crate::migrate::stub_step(&bare, key, WS, dev_a())
            .unwrap()
            .map(|(path, _)| path),
        Some(json),
        "with no `.json` file at all, as for a device born in Loro, the stub"
    );
}

/// A moved device leaves the stub on a pass with nothing to publish, so a
/// change it made in Loro reaches the folder first.
#[test]
fn a_moved_device_writes_the_stub_once_it_has_published() {
    let mut w = World::new();
    let mut a = old_fleet(&mut w, &[dev_a(), dev_d()], &[10]).remove(0);
    let json = store::device_path(&w.key, WS, dev_a());
    let loro = store::loro_path(&w.key, WS, dev_a());
    w.update(&mut a);
    for _ in 0..2 {
        w.profile(&mut a);
    }
    w.shared(&mut a);
    w.shared(&mut a);
    assert!(w.folder.read(&loro).is_ok(), "the reconcile wrote it");
    let old = w.folder.read(&json).unwrap();
    assert!(!crate::crypto::is_loro_format(&old));
    a.doc.remove(uid(10));
    w.shared(&mut a);
    assert_eq!(w.folder.read(&json).unwrap(), old, "the close goes first");
    let published = LoroDoc::new();
    published
        .import(&read_loro(&w.key, &w.folder, dev_a()).snapshot)
        .unwrap();
    let published = loro_doc::to_document(&published).unwrap();
    assert!(published.node(uid(10)).is_none(), "the close is published");
    w.shared(&mut a);
    assert!(crate::crypto::is_loro_format(
        &w.folder.read(&json).unwrap()
    ));
}

/// A device whose profile is lost moves from an empty one. What it wrote
/// to the folder in the old format, which no other device holds, comes
/// back from its own `.json` file there before the stub replaces it.
#[test]
fn a_device_whose_profile_is_lost_takes_back_its_own_old_file() {
    let mut w = World::new();
    let mut a = old_fleet(&mut w, &[dev_a()], &[10]).remove(0);
    a.profile = MemoryStore::new();
    w.update(&mut a);
    w.rounds(&mut [&mut a], 3);
    assert!(a.doc.node(uid(10)).is_some());
    assert!(crate::crypto::is_loro_format(
        &w.folder
            .read(&store::device_path(&w.key, WS, dev_a()))
            .unwrap()
    ));
}

/// Only a pass over the folder reads old-format files: a profile pass reads
/// none, though the profile keeps this device's old `.json` file.
#[test]
fn a_profile_pass_reads_no_old_file() {
    let mut w = World::new();
    let (mut a, _, _) = one_moved(&mut w);
    assert!(
        a.profile
            .read(&store::device_path(&w.key, WS, dev_a()))
            .is_ok()
    );
    assert_eq!(w.profile(&mut a).merged, 1, "its own `.loro` file alone");
    assert!(w.shared(&mut a).merged >= 2, "B's and C's files");
}

/// This device's own `.json` file in the folder that will not open is
/// reported as its own.
#[test]
fn an_own_old_file_that_will_not_open_is_reported_as_own() {
    let mut w = World::new();
    let mut a = old_fleet(&mut w, &[dev_a()], &[10]).remove(0);
    w.update(&mut a);
    for _ in 0..2 {
        w.profile(&mut a);
    }
    w.shared(&mut a);
    w.shared(&mut a);
    let json = store::device_path(&w.key, WS, dev_a());
    w.folder.write(&json, b"damaged").unwrap();
    let report = w.shared(&mut a);
    assert_eq!(report.errors.len(), 1, "{:?}", report.errors);
    assert!(report.errors[0].own);
    assert_eq!(report.errors[0].device, dev_a());
}

// Devices with no old data, and the stub's wait.

/// One pass of `device` over `store` as its profile.
fn pass_in(w: &mut World, store: &MemoryStore, device: &mut Device) -> SyncReport {
    w.pass_on(store, Target::Profile, device)
}

/// A device with no old data starts in Loro: its first pass writes its
/// `.loro` file, keeps no old view, and backs nothing up.
#[test]
fn a_device_with_no_old_data_starts_in_loro() {
    let mut w = World::new();
    let mut a = w.old(dev_a());
    w.update(&mut a);
    a.doc = base_doc();
    let report = w.profile(&mut a);
    assert!(report.errors.is_empty(), "{:?}", report.errors);
    let file = read_loro(&w.key, &a.profile, dev_a());
    assert!(file.old_view.is_none(), "nothing to reconcile");
    assert!(
        a.profile
            .read(&store::premigration_path(&w.key, WS, dev_a()))
            .is_err()
    );
    let held = LoroDoc::new();
    held.import(&file.snapshot).unwrap();
    let held = loro_doc::to_document(&held).unwrap();
    assert!(
        held.node(ws_of(&a.doc)).is_some(),
        "the first pass wrote it"
    );
}

/// A moved device that has something to publish on every pass still leaves
/// the stub, once the folder holds what it held when the stub was due.
#[test]
fn a_device_that_publishes_on_every_pass_still_writes_the_stub() {
    let mut w = World::new();
    let mut a = old_fleet(&mut w, &[dev_a(), dev_d()], &[10]).remove(0);
    let json = store::device_path(&w.key, WS, dev_a());
    w.update(&mut a);
    for _ in 0..2 {
        w.profile(&mut a);
    }
    let mut stubbed = false;
    for n in 0..6 {
        w.add_tab(&mut a, 100 + n);
        w.shared(&mut a);
        stubbed |= crate::crypto::is_loro_format(&w.folder.read(&json).unwrap());
    }
    assert!(stubbed, "the stub never waits for an idle pass");
}

/// A pass over a profile that holds only this device's `.loro` file counts
/// that file among the files it merged, as the old format counts its own.
#[test]
fn a_loro_pass_counts_this_devices_own_file() {
    let mut w = World::new();
    let mut a = old_fleet(&mut w, &[dev_a()], &[10]).remove(0);
    w.update_and_move(&mut a);
    let store = MemoryStore::new();
    let path = store::loro_path(&w.key, WS, dev_a());
    store.write(&path, &a.profile.read(&path).unwrap()).unwrap();
    let mut fresh = w.old(dev_a());
    w.update(&mut fresh);
    let report = pass_in(&mut w, &store, &mut fresh);
    assert_eq!(report.merged, 1);
    assert!(fresh.doc.node(uid(10)).is_some());
}

/// A reader with no profile, such as one that reads what the folder
/// publishes, reads a moved device's `.loro` file and an old device's
/// `.json` file alike.
#[test]
fn a_reader_with_no_profile_reads_every_device_in_the_folder() {
    let mut w = World::new();
    let (mut a, _, mut c) = one_moved(&mut w);
    w.add_tab(&mut a, 20);
    w.round(&mut a);
    w.add_tab(&mut c, 30);
    w.round(&mut c);
    let mut reader = w.old(dev_d());
    w.update(&mut reader);
    reader.doc = Document::new();
    let report = w.shared(&mut reader);
    assert!(report.errors.is_empty(), "{:?}", report.errors);
    for n in [10, 20, 30] {
        assert!(reader.doc.node(uid(n)).is_some(), "{n}");
    }
}

/// This device's `.loro` file deleted from a store is written again by the
/// next pass, though nothing changed since the last.
#[test]
fn a_deleted_loro_file_is_written_again() {
    let mut w = World::new();
    let mut a = old_fleet(&mut w, &[dev_a()], &[10]).remove(0);
    w.update_and_move(&mut a);
    w.rounds(&mut [&mut a], 2);
    let path = store::loro_path(&w.key, WS, dev_a());
    for store in [&w.folder, &a.profile] {
        assert!(store.read(&path).is_ok());
    }
    w.folder.remove(&path);
    w.shared(&mut a);
    assert!(
        w.folder.read(&path).is_ok(),
        "the folder's is written again"
    );
    a.profile.remove(&path);
    w.profile(&mut a);
    assert!(
        a.profile.read(&path).is_ok(),
        "the profile's is written again"
    );
}

/// A device started again, whose first pass carries an edit made before
/// it, writes on that pass and then nothing while nothing changes.
#[test]
fn a_device_started_again_writes_nothing_while_idle() {
    let mut w = World::new();
    let mut a = w.old(dev_a());
    w.update(&mut a);
    a.copies.set_shared_folder(false);
    a.doc = base_doc();
    w.profile(&mut a);
    w.profile(&mut a);
    w.update(&mut a);
    a.copies.set_shared_folder(false);
    let now = w.tick();
    let ws = ws_of(&base_doc());
    a.doc.add_workspace("Third", None, uid(40), dev_a(), now);
    let _ = ws;
    w.profile(&mut a);
    let path = store::loro_path(&w.key, WS, dev_a());
    let written = a.profile.read(&path).unwrap();
    w.profile(&mut a);
    assert_eq!(a.profile.read(&path).unwrap(), written, "an idle pass");
}

/// A first time reading leaves the stamps a `.loro` file holds as they were
/// written: in Loro a stamp is a label, and writing it again would beat a
/// concurrent edit.
#[test]
fn a_first_time_reading_leaves_the_stamps_a_loro_file_holds() {
    let mut w = World::new();
    let mut a = w.old(dev_a());
    w.update(&mut a);
    a.doc = base_doc();
    let ahead = w.now + 3_600_000;
    let ws = ws_of(&a.doc);
    a.doc
        .add_tab(ws, "T", "https://t.example/", uid(10), dev_a(), ahead);
    w.profile(&mut a);
    w.update(&mut a);
    let now = w.tick();
    sync_remembering(
        &a.profile,
        &w.key,
        dev_a(),
        WS,
        &mut a.doc,
        now,
        Target::Profile,
        Some(now),
        &mut a.copies,
    )
    .unwrap();
    assert_eq!(a.doc.node(uid(10)).unwrap().content_at, ahead);
    let file = read_loro(&w.key, &a.profile, dev_a());
    let held = LoroDoc::new();
    held.import(&file.snapshot).unwrap();
    let held = loro_doc::to_document(&held).unwrap();
    assert_eq!(held.node(uid(10)).unwrap().content_at, ahead);
}

/// A device whose profile `.loro` file does not open publishes nothing to
/// the folder: an empty document there would stand for what the damaged
/// file holds.
#[test]
fn a_damaged_profile_file_publishes_nothing_to_the_folder() {
    let mut w = World::new();
    let mut a = w.old(dev_a());
    w.update(&mut a);
    a.doc = base_doc();
    w.profile(&mut a);
    let path = store::loro_path(&w.key, WS, dev_a());
    a.profile.write(&path, b"damaged").unwrap();
    w.update(&mut a);
    let report = w.profile(&mut a);
    assert!(report.refused_write);
    w.shared(&mut a);
    assert!(w.folder.read(&path).is_err(), "nothing published");
}

/// A move waiting on a file syncs in the old format, and takes nothing more
/// from the old-format files than that pass does.
#[test]
fn a_waiting_move_reads_the_old_files_once() {
    let mut w = World::new();
    let mut fleet = old_fleet(&mut w, &[dev_a(), dev_b()], &[10]);
    let mut a = fleet.remove(0);
    let damaged = store::loro_path(&w.key, WS, dev_c());
    w.folder.write(&damaged, b"damaged").unwrap();
    w.update(&mut a);
    w.profile(&mut a);
    w.profile(&mut a);
    let report = w.shared(&mut a);
    assert_eq!(report.merged, 2, "A's own `.json` file and B's");
}

/// A profile restored from before the move moves again, and its first pass
/// over the folder carries what this device's own file there holds, a
/// close made in Loro since, so the close holds from that pass on.
#[test]
fn a_move_again_reads_this_devices_own_file_in_the_folder_at_once() {
    let mut w = World::new();
    let mut a = old_fleet(&mut w, &[dev_a(), dev_d()], &[10, 11]).remove(0);
    let backup = copy_of(&a.profile);
    w.update_and_move(&mut a);
    a.doc.remove(uid(10));
    w.rounds(&mut [&mut a], 2);
    a.profile = backup;
    w.update(&mut a);
    for _ in 0..2 {
        w.profile(&mut a);
    }
    // The folder's `.json` file is the stub, so nothing is backed up
    // there, and this pass reconciles.
    w.shared(&mut a);
    w.profile(&mut a);
    assert!(read_loro(&w.key, &a.profile, dev_a()).old_view.is_none());
    assert!(a.doc.node(uid(10)).is_none(), "the close holds at once");
    assert!(a.doc.node(uid(11)).is_some());
}

/// The stub waits while the folder's listing leaves this device's own
/// `.json` file out, since the bridge reads it only as listed.
#[test]
fn the_stub_waits_for_the_folder_to_list_the_json_file() {
    let mut w = World::new();
    let mut a = old_fleet(&mut w, &[dev_a()], &[10]).remove(0);
    let json = store::device_path(&w.key, WS, dev_a());
    w.hidden = vec![json.clone()];
    w.update(&mut a);
    w.rounds(&mut [&mut a], 5);
    let is_stub = |w: &World| crate::crypto::is_loro_format(&w.folder.read(&json).unwrap());
    assert!(!is_stub(&w), "no stub while the file is unlisted");
    w.hidden.clear();
    w.rounds(&mut [&mut a], 3);
    assert!(is_stub(&w));
}
