// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! Two to four devices joined by connections whose bytes the tests carry,
//! with and without a shared folder beside them.

use loro::{ExportMode, LoroDoc};
use proptest::prelude::*;

use crate::crypto::Key;
use crate::direct::{
    Closed, Connection, Event, MAX_ARRIVED, MAX_MESSAGE, MAX_PLACE, MAX_PLACES, Place, Quote,
};
use crate::loro_doc;
use crate::loro_file::{self, LoroFile};
use crate::store::{self, DeviceId, MemoryStore, StorageProvider};
use crate::sync::{FileCopies, Target, sync_remembering};
use crate::types::test_support::{base_doc, dev_a, dev_b, test_key, uid, ws_of};
use crate::types::{Document, NodeId};

const WS: &str = "workspaces";
const BASE: u64 = 1_800_000_000_000;

struct Device {
    id: DeviceId,
    profile: MemoryStore,
    copies: FileCopies,
    doc: Document,
}

/// Devices that share one document's history, each with a profile of its own.
struct World {
    key: Key,
    folder: MemoryStore,
    now: u64,
    devices: Vec<Device>,
    /// The Loro peer the last session was given.
    peer: u64,
}

impl World {
    fn new(count: usize) -> Self {
        let doc = base_doc();
        let seeded = LoroDoc::new();
        seeded.set_peer_id(1000).unwrap();
        loro_doc::seed(&seeded, &doc).unwrap();
        let mut world = World {
            key: test_key(),
            folder: MemoryStore::new(),
            now: BASE,
            devices: Vec::new(),
            peer: count as u64,
        };
        for n in 0..count {
            let id = DeviceId::from_bytes([n as u8 + 1; 16]);
            let profile = MemoryStore::new();
            let path = store::loro_path(&world.key, WS, id);
            let file = LoroFile {
                snapshot: seeded.export(ExportMode::Snapshot).unwrap(),
                local: Vec::new(),
                vv: seeded.oplog_vv(),
                seen: Default::default(),
                old_view: None,
            };
            let sealed = loro_file::seal(&world.key, &path, &file).unwrap();
            profile.write(&path, &sealed).unwrap();
            world.devices.push(Device {
                id,
                profile,
                copies: FileCopies::with_peer(n as u64 + 1),
                doc: doc.clone(),
            });
            world.pass(n, Target::Profile);
        }
        world
    }

    fn pass(&mut self, n: usize, target: Target) {
        self.now += 1000;
        let device = &mut self.devices[n];
        device.copies.set_timer_now(Some(self.now));
        device.copies.set_shared_folder(true);
        let store = match target {
            Target::Profile => &device.profile,
            Target::Shared => &self.folder,
        };
        let report = sync_remembering(
            store,
            &self.key,
            device.id,
            WS,
            &mut device.doc,
            self.now,
            target,
            None,
            &mut device.copies,
        )
        .unwrap();
        assert!(report.errors.is_empty(), "{:?}", report.errors);
    }

    /// Starts a device again from its profile, so an edit no pass carried is
    /// lost, and the history its file was trimmed of with it.
    fn restart(&mut self, n: usize) {
        self.peer += 1;
        self.devices[n].copies = FileCopies::with_peer(self.peer);
        self.devices[n].doc = Document::new();
        self.pass(n, Target::Profile);
    }

    /// A host's whole pass: its profile, the folder, its profile again.
    fn round(&mut self, n: usize) {
        self.pass(n, Target::Profile);
        self.pass(n, Target::Shared);
        self.pass(n, Target::Profile);
    }

    fn add(&mut self, n: usize, tab: u128) -> NodeId {
        self.now += 1000;
        let device = &mut self.devices[n];
        let ws = ws_of(&device.doc);
        let url = format!("https://{tab}.example/");
        device
            .doc
            .add_tab(ws, format!("T{tab}"), url, uid(tab), device.id, self.now)
    }

    fn rename(&mut self, n: usize, tab: NodeId, name: &str) {
        self.now += 1000;
        let device = &mut self.devices[n];
        if device.doc.nodes.contains_key(&tab) {
            device.doc.rename(tab, name, device.id, self.now);
        }
    }

    fn close(&mut self, n: usize, tab: NodeId) {
        self.devices[n].doc.nodes.remove(&tab);
    }

    fn holds(&self, n: usize, tab: NodeId) -> bool {
        self.devices[n].doc.nodes.contains_key(&tab)
    }

    fn assert_same(&self) {
        for device in &self.devices[1..] {
            assert_eq!(device.doc.nodes, self.devices[0].doc.nodes);
        }
    }
}

/// A connection between two devices of a world, as their hosts drive it.
struct Link {
    ends: [(usize, Connection); 2],
    /// How many bytes each end has sent.
    sent: [usize; 2],
    behind: usize,
}

impl Link {
    fn open(world: &World, from: usize, to: usize) -> Self {
        let end = |n: usize, starts| {
            let id = world.devices[n].id;
            (n, Connection::new(&world.key, id, starts, 0).unwrap())
        };
        Link {
            ends: [end(from, true), end(to, false)],
            sent: [0, 0],
            behind: 0,
        }
    }

    /// Carries what each end has to send, in pieces of `piece` bytes, and
    /// runs the passes the hosts would. Whether anything moved.
    fn step(&mut self, world: &mut World, piece: usize) -> bool {
        let mut moved = false;
        for from in 0..2 {
            let (n, end) = &mut self.ends[from];
            let device = &mut world.devices[*n];
            end.advance(&world.key, &[(WS, &mut device.copies)])
                .unwrap();
            let bytes = end.take_output();
            self.sent[from] += bytes.len();
            moved |= !bytes.is_empty();
            let (n, end) = &mut self.ends[1 - from];
            let mut changed = false;
            for bytes in bytes.chunks(piece) {
                let device = &mut world.devices[*n];
                let held = &mut [(WS, &mut device.copies)];
                for event in end.receive(&world.key, bytes, held, 0).unwrap() {
                    match event {
                        Event::Changed(name) => {
                            assert_eq!(name, WS);
                            changed = true;
                        }
                        Event::Behind(_) => self.behind += 1,
                        Event::Joined(_) | Event::Placed => {}
                    }
                }
            }
            let n = *n;
            if changed {
                world.pass(n, Target::Profile);
            }
        }
        moved
    }

    fn settle(&mut self, world: &mut World) {
        for _ in 0..50 {
            if !self.step(world, usize::MAX) {
                return;
            }
        }
        panic!("the two never stopped talking");
    }
}

#[test]
fn changes_made_apart_and_then_together_reach_both() {
    let mut world = World::new(2);
    let a = world.add(0, 10);
    let b = world.add(1, 11);
    world.pass(0, Target::Profile);
    world.pass(1, Target::Profile);
    let mut link = Link::open(&world, 0, 1);
    link.settle(&mut world);
    assert!(world.holds(1, a) && world.holds(0, b));
    world.assert_same();
    assert_eq!(link.ends[0].1.other(), Some(world.devices[1].id));

    world.rename(0, b, "Renamed");
    world.pass(0, Target::Profile);
    link.settle(&mut world);
    world.close(1, a);
    world.pass(1, Target::Profile);
    link.settle(&mut world);
    assert_eq!(
        world.devices[1].doc.node(b).unwrap().content.name,
        "Renamed"
    );
    assert!(!world.holds(0, a));
    world.assert_same();
    assert_eq!(link.behind, 0);
}

#[test]
fn one_change_costs_one_small_message_each_way_and_then_silence() {
    let mut world = World::new(2);
    for n in 0..200 {
        world.add(0, 100 + n);
    }
    world.pass(0, Target::Profile);
    let mut link = Link::open(&world, 0, 1);
    link.settle(&mut world);
    link.sent = [0, 0];
    world.rename(0, uid(100), "Renamed");
    world.pass(0, Target::Profile);
    link.settle(&mut world);
    world.assert_same();
    assert!(link.sent[0] < 2500, "{:?}", link.sent);
    assert!(link.sent[1] < 500, "{:?}", link.sent);
    link.sent = [0, 0];
    world.pass(0, Target::Profile);
    world.pass(1, Target::Profile);
    link.settle(&mut world);
    assert_eq!(link.sent, [0, 0]);
}

#[test]
fn bytes_may_arrive_in_any_pieces() {
    for piece in [1, 2, 3, 50, 1000] {
        let mut world = World::new(2);
        let tab = world.add(0, 10);
        world.pass(0, Target::Profile);
        let mut link = Link::open(&world, 0, 1);
        while link.step(&mut world, piece) {}
        assert!(world.holds(1, tab), "{piece}");
    }
}

#[test]
fn a_message_longer_than_one_frame_arrives_whole() {
    let mut world = World::new(2);
    for n in 0..1500 {
        world.add(0, 100 + n);
    }
    world.pass(0, Target::Profile);
    let mut link = Link::open(&world, 0, 1);
    link.settle(&mut world);
    assert!(link.sent[0] > 65535, "{:?}", link.sent);
    world.assert_same();
}

#[test]
fn a_device_passes_on_what_another_gave_it() {
    let mut world = World::new(3);
    let mut near = Link::open(&world, 0, 1);
    let mut far = Link::open(&world, 2, 1);
    near.settle(&mut world);
    far.settle(&mut world);
    let tab = world.add(0, 10);
    world.pass(0, Target::Profile);
    near.settle(&mut world);
    far.settle(&mut world);
    assert!(world.holds(2, tab));
    // It came from there, so it does not go back.
    near.sent = [0, 0];
    near.settle(&mut world);
    assert_eq!(near.sent, [0, 0]);
    world.assert_same();
}

#[test]
fn an_edit_made_before_a_change_arrives_is_not_later_than_it() {
    // Both rename the tab before either hears of the other, so both devices
    // must come to one name, and it is the one the folder alone would give.
    let outcome = |direct: bool| {
        let mut world = World::new(2);
        let tab = world.add(0, 10);
        world.round(0);
        world.round(1);
        world.round(0);
        world.rename(0, tab, "From A");
        world.pass(0, Target::Profile);
        world.rename(1, tab, "From B");
        if direct {
            Link::open(&world, 0, 1).settle(&mut world);
        } else {
            for n in [0, 1, 0, 1] {
                world.round(n);
            }
        }
        world.assert_same();
        world.devices[0].doc.node(tab).unwrap().content.name.clone()
    };
    assert_eq!(outcome(true), outcome(false));
}

#[test]
fn a_document_yet_to_be_read_is_neither_named_nor_sent() {
    let mut world = World::new(2);
    let tab = world.add(0, 10);
    world.pass(0, Target::Profile);
    let copies = std::mem::take(&mut world.devices[1].copies);
    let mut link = Link::open(&world, 0, 1);
    link.settle(&mut world);
    assert!(!world.holds(1, tab));
    // Once a pass has read it, the open connection carries it.
    world.devices[1].copies = copies;
    link.settle(&mut world);
    assert!(world.holds(1, tab));
}

#[test]
fn a_device_trimmed_past_waits_for_the_folder_and_then_goes_on() {
    let mut world = World::new(2);
    let old = world.add(0, 10);
    for n in [0, 1, 0, 1] {
        world.round(n);
    }
    world.assert_same();
    // Device 1 is away past a hundred days, and device 0 trims without it.
    world.close(0, old);
    world.round(0);
    world.now += 100 * 24 * 60 * 60 * 1000;
    let new = world.add(0, 11);
    world.round(0);
    world.round(0);
    world.restart(0);
    let mut link = Link::open(&world, 0, 1);
    link.settle(&mut world);
    assert!(link.behind > 0);
    assert!(!world.holds(1, new));
    for n in [1, 0, 1] {
        world.round(n);
    }
    assert!(world.holds(1, new) && !world.holds(1, old));
    let tab = world.add(1, 12);
    world.pass(1, Target::Profile);
    link.settle(&mut world);
    assert!(world.holds(0, tab));
    world.assert_same();
}

#[test]
fn changes_past_what_may_wait_for_a_pass_are_left_for_the_folder() {
    let mut world = World::new(2);
    let mut link = Link::open(&world, 0, 1);
    link.settle(&mut world);
    // Changes no pass has taken in yet fill what may wait.
    world.devices[1]
        .copies
        .arrived
        .push(crate::sync_loro::Arrived {
            update: vec![0; MAX_ARRIVED],
            version: Default::default(),
        });
    let tab = world.add(0, 10);
    world.pass(0, Target::Profile);
    link.step(&mut world, usize::MAX);
    assert!(link.behind > 0, "the document waits for the folder");
    assert_eq!(
        world.devices[1].copies.arrived.len(),
        1,
        "nothing more is held"
    );

    world.devices[1].copies.arrived.clear();
    world.round(0);
    world.round(1);
    assert!(world.holds(1, tab), "the folder brings it");
}

#[test]
fn a_tab_closed_while_two_devices_had_no_folder_stays_closed() {
    let mut world = World::new(3);
    for n in [0, 1, 2, 0, 1, 2] {
        world.round(n);
    }
    let tab = world.add(1, 10);
    world.pass(1, Target::Profile);
    Link::open(&world, 0, 1).settle(&mut world);
    // Device 1 never hears of the close over the connection, and device 2
    // goes on using the folder alone for forty days.
    world.close(0, tab);
    world.pass(0, Target::Profile);
    world.now += 40 * 24 * 60 * 60 * 1000;
    for n in 0..3 {
        world.add(2, 20 + n);
        world.round(2);
    }
    for n in [0, 1, 2, 0, 1, 2, 0, 1, 2] {
        world.round(n);
    }
    world.assert_same();
    assert!(!world.holds(0, tab));
    assert!(world.holds(0, uid(20)));
}

fn shaken(world: &World) -> (Connection, Connection) {
    let a = Connection::new(&world.key, dev_a(), true, 0).unwrap();
    let b = Connection::new(&world.key, dev_b(), false, 0).unwrap();
    (a, b)
}

/// A pair past the handshake, with the starting end's hello still to go.
fn opened(world: &World) -> (Connection, Connection) {
    let (mut a, mut b) = shaken(world);
    b.receive(&world.key, &a.take_output(), &mut [], 0).unwrap();
    a.receive(&world.key, &b.take_output(), &mut [], 0).unwrap();
    (a, b)
}

#[test]
fn another_key_ends_at_the_first_message_with_no_answer() {
    let world = World::new(1);
    let (mut a, _) = shaken(&world);
    let other = Key::from_bytes(&[0x55; 32]).unwrap();
    let mut b = Connection::new(&other, dev_b(), false, 0).unwrap();
    let got = b.receive(&other, &a.take_output(), &mut [], 0);
    assert_eq!(got, Err(Closed::Handshake));
    assert!(b.take_output().is_empty());
    assert_eq!(b.receive(&other, &[], &mut [], 0), Err(Closed::Handshake));
}

#[test]
fn a_replayed_start_learns_nothing_of_the_user() {
    let world = World::new(1);
    let (mut a, mut b) = shaken(&world);
    let start = a.take_output();
    b.receive(&world.key, &start, &mut [], 0).unwrap();
    a.receive(&world.key, &b.take_output(), &mut [], 0).unwrap();
    a.advance(&world.key, &[]).unwrap();
    let hello = a.take_output();

    let mut again = Connection::new(&world.key, dev_b(), false, 0).unwrap();
    again.receive(&world.key, &start, &mut [], 0).unwrap();
    again.advance(&world.key, &[]).unwrap();
    // One handshake message and its length, with no hello after it.
    assert_eq!(again.take_output().len(), 50);
    let got = again.receive(&world.key, &hello, &mut [], 0);
    assert_eq!(got, Err(Closed::Protocol));
    assert_eq!(again.other(), None);
}

#[test]
fn changed_repeated_and_reflected_messages_are_refused() {
    let world = World::new(1);
    let hello = |a: &mut Connection| {
        a.advance(&world.key, &[]).unwrap();
        a.take_output()
    };
    let (mut a, mut b) = opened(&world);
    let mut bytes = hello(&mut a);
    *bytes.last_mut().unwrap() ^= 1;
    let got = b.receive(&world.key, &bytes, &mut [], 0);
    assert_eq!(got, Err(Closed::Protocol));

    let (mut a, mut b) = opened(&world);
    let bytes = hello(&mut a);
    b.receive(&world.key, &bytes, &mut [], 0).unwrap();
    let got = b.receive(&world.key, &bytes, &mut [], 0);
    assert_eq!(got, Err(Closed::Protocol));

    let (mut a, _) = opened(&world);
    let bytes = hello(&mut a);
    let got = a.receive(&world.key, &bytes, &mut [], 0);
    assert_eq!(got, Err(Closed::Protocol));
}

#[test]
fn a_connection_back_to_the_same_device_ends() {
    let world = World::new(1);
    let mut a = Connection::new(&world.key, dev_a(), true, 0).unwrap();
    let mut b = Connection::new(&world.key, dev_a(), false, 0).unwrap();
    b.receive(&world.key, &a.take_output(), &mut [], 0).unwrap();
    a.receive(&world.key, &b.take_output(), &mut [], 0).unwrap();
    a.advance(&world.key, &[]).unwrap();
    let got = b.receive(&world.key, &a.take_output(), &mut [], 0);
    assert_eq!(got, Err(Closed::Itself));
}

#[test]
fn both_ends_keep_the_same_one_of_two_connections() {
    let world = World::new(1);
    for (first, second) in [(dev_a(), dev_b()), (dev_b(), dev_a())] {
        let mut a = Connection::new(&world.key, first, true, 0).unwrap();
        let mut b = Connection::new(&world.key, second, false, 0).unwrap();
        b.receive(&world.key, &a.take_output(), &mut [], 0).unwrap();
        a.receive(&world.key, &b.take_output(), &mut [], 0).unwrap();
        a.advance(&world.key, &[]).unwrap();
        b.receive(&world.key, &a.take_output(), &mut [], 0).unwrap();
        b.advance(&world.key, &[]).unwrap();
        a.receive(&world.key, &b.take_output(), &mut [], 0).unwrap();
        assert_eq!(a.is_kept(), first < second);
        assert_eq!(b.is_kept(), first < second);
    }
}

#[test]
fn a_silent_end_is_asked_and_then_dropped() {
    let world = World::new(1);
    let (mut a, _) = shaken(&world);
    a.tick(4_999).unwrap();
    assert_eq!(a.tick(5_000), Err(Closed::Silent));

    let (mut a, mut b) = opened(&world);
    a.advance(&world.key, &[]).unwrap();
    b.receive(&world.key, &a.take_output(), &mut [], 0).unwrap();
    b.advance(&world.key, &[]).unwrap();
    a.receive(&world.key, &b.take_output(), &mut [], 0).unwrap();
    a.tick(29_999).unwrap();
    assert!(a.take_output().is_empty());
    a.tick(30_000).unwrap();
    b.receive(&world.key, &a.take_output(), &mut [], 30_000)
        .unwrap();
    let answer = b.take_output();
    assert!(!answer.is_empty());
    a.receive(&world.key, &answer, &mut [], 30_100).unwrap();
    a.tick(40_000).unwrap();
    a.tick(60_100).unwrap();
    assert_eq!(a.tick(70_100), Err(Closed::Silent));
}

/// What a holder of the key could send past the handshake, built by hand.
struct Raw(snow::TransportState);

impl Raw {
    fn open(world: &World) -> (Raw, Connection) {
        let psk = world.key.direct_psk();
        let mut raw = snow::Builder::new("Noise_NNpsk0_25519_AESGCM_SHA256".parse().unwrap())
            .prologue(b"sval-direct 1")
            .unwrap()
            .psk(0, &psk)
            .unwrap()
            .build_initiator()
            .unwrap();
        let mut b = Connection::new(&world.key, dev_b(), false, 0).unwrap();
        let mut out = [0; 48];
        raw.write_message(&[], &mut out).unwrap();
        b.receive(&world.key, &framed(&out), &mut [], 0).unwrap();
        raw.read_message(&b.take_output()[2..], &mut [0; 48])
            .unwrap();
        (Raw(raw.into_transport_mode().unwrap()), b)
    }

    fn seal(&mut self, plain: &[u8]) -> Vec<u8> {
        let mut out = vec![0; plain.len() + 16];
        self.0.write_message(plain, &mut out).unwrap();
        framed(&out)
    }
}

fn framed(bytes: &[u8]) -> Vec<u8> {
    [&(bytes.len() as u16).to_be_bytes()[..], bytes].concat()
}

const HELLO: &str = r#"{"device":"0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a","minor":9,"documents":{}}"#;

#[test]
fn a_message_past_the_limit_ends_the_connection() {
    let world = World::new(1);
    let (mut raw, mut b) = Raw::open(&world);
    let chunk = vec![0; 65_000];
    let mut held = 0;
    let ended = loop {
        let sealed = raw.seal(&chunk);
        match b.receive(&world.key, &sealed, &mut [], 0) {
            Ok(_) => held += chunk.len() - 1,
            Err(closed) => break closed,
        }
    };
    assert_eq!(ended, Closed::TooLong);
    assert!(held <= MAX_MESSAGE);

    let (mut raw, mut b) = Raw::open(&world);
    let got = b.receive(&world.key, &raw.seal(&[0]), &mut [], 0);
    assert_eq!(got, Err(Closed::Protocol));
}

#[test]
fn an_unknown_message_is_skipped_and_one_before_the_hello_is_not() {
    let world = World::new(1);
    let (mut raw, mut b) = Raw::open(&world);
    let hello = [&[1, 1], HELLO.as_bytes()].concat();
    let got = b
        .receive(&world.key, &raw.seal(&hello), &mut [], 0)
        .unwrap();
    assert!(matches!(got[..], [Event::Joined(_)]));
    let got = b.receive(&world.key, &raw.seal(&[1, 200, 1, 2]), &mut [], 0);
    assert_eq!(got, Ok(Vec::new()));

    let (mut raw, mut b) = Raw::open(&world);
    let got = b.receive(&world.key, &raw.seal(&[1, 200]), &mut [], 0);
    assert_eq!(got, Err(Closed::Protocol));
}

fn place(tab: &str, at: f64) -> Place {
    Place {
        tab: tab.into(),
        url: "https://example.com/a".into(),
        at,
        device: "0a".repeat(16),
        quote: Some(Quote {
            exact: "where the reader was".into(),
            prefix: "before ".into(),
            suffix: " after".into(),
        }),
        age: 0,
    }
}

/// Two ends past their hellos, with nothing left to say.
fn joined(world: &mut World) -> Link {
    let mut link = Link::open(world, 0, 1);
    link.settle(world);
    link
}

/// Carries what end `from` of `link` has to send to the other, and gives
/// the places that arrive.
fn carry(link: &mut Link, world: &mut World, from: usize, now: u64) -> Result<Vec<Place>, Closed> {
    let bytes = link.ends[from].1.take_output();
    let (n, end) = &mut link.ends[1 - from];
    let device = &mut world.devices[*n];
    end.receive(&world.key, &bytes, &mut [(WS, &mut device.copies)], now)?;
    Ok(end.take_places())
}

#[test]
fn a_place_reaches_the_other_end_as_it_was_sent() {
    let mut world = World::new(2);
    let mut link = joined(&mut world);
    let mut sent = place("t1", 0.4);
    sent.age = 1_500;
    assert_eq!(link.ends[0].1.place(sent.clone(), 10_000), Ok(false));
    assert_eq!(carry(&mut link, &mut world, 0, 10_000), Ok(vec![sent]));
    assert_eq!(carry(&mut link, &mut world, 0, 10_000), Ok(Vec::new()));
}

#[test]
fn places_go_once_a_second_and_only_the_newest_for_a_tab() {
    let mut world = World::new(2);
    let mut link = joined(&mut world);
    let end = &mut link.ends[0].1;
    assert_eq!(end.place(place("t1", 0.1), 10_000), Ok(false));
    assert_eq!(end.place(place("t1", 0.2), 10_100), Ok(true));
    assert_eq!(end.place(place("t1", 0.3), 10_200), Ok(true));
    assert_eq!(end.place(place("t2", 0.5), 10_300), Ok(true));
    assert_eq!(
        carry(&mut link, &mut world, 0, 10_300),
        Ok(vec![place("t1", 0.1)])
    );
    link.ends[0].1.tick(10_900).unwrap();
    assert_eq!(carry(&mut link, &mut world, 0, 10_900), Ok(Vec::new()));
    link.ends[0].1.tick(11_000).unwrap();
    assert_eq!(
        carry(&mut link, &mut world, 0, 11_000),
        Ok(vec![place("t1", 0.3), place("t2", 0.5)])
    );
}

#[test]
fn a_place_waits_for_the_hellos() {
    let mut world = World::new(2);
    let mut link = Link::open(&world, 0, 1);
    assert_eq!(link.ends[0].1.place(place("t1", 0.4), 0), Ok(true));
    link.settle(&mut world);
    link.ends[0].1.tick(1).unwrap();
    assert_eq!(
        carry(&mut link, &mut world, 0, 1),
        Ok(vec![place("t1", 0.4)])
    );
}

#[test]
fn a_place_too_long_or_off_the_page_is_never_sent() {
    let mut world = World::new(2);
    let mut link = joined(&mut world);
    let mut long = place("t1", 0.4);
    long.quote.as_mut().unwrap().exact = "x".repeat(MAX_PLACE);
    let end = &mut link.ends[0].1;
    assert_eq!(end.place(long, 10_000), Ok(false));
    assert_eq!(end.place(place("t1", 1.5), 10_000), Ok(false));
    assert_eq!(end.place(place("t1", f64::NAN), 10_000), Ok(false));
    assert_eq!(end.place(place("", 0.2), 10_000), Ok(false));
    assert!(end.take_output().is_empty());
}

/// An end past the hello from a hand-built other end.
fn greeted(world: &World) -> (Raw, Connection) {
    let (mut raw, mut b) = Raw::open(world);
    let hello = [&[1, 1], HELLO.as_bytes()].concat();
    b.receive(&world.key, &raw.seal(&hello), &mut [], 0)
        .unwrap();
    (raw, b)
}

fn sealed_places(raw: &mut Raw, places: &[Place]) -> Vec<u8> {
    let body = serde_json::to_vec(places).unwrap();
    raw.seal(&[&[1, 7], &body[..]].concat())
}

#[test]
fn places_sent_faster_than_once_a_second_end_the_connection() {
    let world = World::new(1);
    let (mut raw, mut b) = greeted(&world);
    // A few held up on the way may arrive together.
    for _ in 0..3 {
        let sealed = sealed_places(&mut raw, &[place("t1", 0.2)]);
        b.receive(&world.key, &sealed, &mut [], 5_000).unwrap();
    }
    let sealed = sealed_places(&mut raw, &[place("t1", 0.2)]);
    let got = b.receive(&world.key, &sealed, &mut [], 5_000);
    assert_eq!(got, Err(Closed::TooMany));

    // At one a second, they go on for ever.
    let (mut raw, mut b) = greeted(&world);
    for second in 0..20 {
        let sealed = sealed_places(&mut raw, &[place("t1", 0.2)]);
        b.receive(&world.key, &sealed, &mut [], second * 1_000)
            .unwrap();
    }
    assert_eq!(b.take_places().len(), 20);
}

#[test]
fn a_place_past_the_limit_ends_the_connection() {
    let world = World::new(1);
    let (mut raw, mut b) = greeted(&world);
    let mut long = place("t1", 0.4);
    long.quote.as_mut().unwrap().exact = "x".repeat(MAX_PLACE);
    let sealed = sealed_places(&mut raw, &[long]);
    assert_eq!(
        b.receive(&world.key, &sealed, &mut [], 0),
        Err(Closed::TooLong)
    );

    let (mut raw, mut b) = greeted(&world);
    let many: Vec<Place> = (0..=MAX_PLACES)
        .map(|n| place(&n.to_string(), 0.1))
        .collect();
    let sealed = sealed_places(&mut raw, &many);
    assert_eq!(
        b.receive(&world.key, &sealed, &mut [], 0),
        Err(Closed::TooLong)
    );

    let (mut raw, mut b) = greeted(&world);
    let sealed = sealed_places(&mut raw, &[place("t1", -0.1)]);
    assert_eq!(
        b.receive(&world.key, &sealed, &mut [], 0),
        Err(Closed::TooLong)
    );
}

#[test]
fn an_end_keeps_no_more_places_than_the_limit() {
    let world = World::new(1);
    let (mut raw, mut b) = greeted(&world);
    for second in 0..3 {
        let many: Vec<Place> = (0..MAX_PLACES)
            .map(|n| place(&n.to_string(), 0.1))
            .collect();
        let sealed = sealed_places(&mut raw, &many);
        b.receive(&world.key, &sealed, &mut [], second * 1_000)
            .unwrap();
    }
    assert_eq!(b.take_places().len(), MAX_PLACES);
}

/// One step of a run of devices: an edit, a pass, or the network.
#[derive(Debug, Clone)]
enum Act {
    Add(usize),
    Rename(usize, usize),
    Close(usize, usize),
    Pass(usize),
    Round(usize),
    Carry(usize),
    Drop(usize),
    Restart(usize),
}

fn act() -> impl Strategy<Value = Act> {
    prop_oneof![
        3 => (0..3usize).prop_map(Act::Add),
        3 => (0..3usize, any::<usize>()).prop_map(|(n, t)| Act::Rename(n, t)),
        3 => (0..3usize, any::<usize>()).prop_map(|(n, t)| Act::Close(n, t)),
        3 => (0..3usize).prop_map(Act::Pass),
        2 => (0..3usize).prop_map(Act::Round),
        6 => (0..3usize).prop_map(Act::Carry),
        1 => (0..3usize).prop_map(Act::Drop),
        1 => (0..3usize).prop_map(Act::Restart),
    ]
}

proptest! {
    #![proptest_config(ProptestConfig::with_cases(96))]

    /// Whatever is edited, dropped and carried by the folder at once, the
    /// devices end alike, and a tab that was closed stays closed. Connections
    /// alone get there unless the folder took part: a device trims the files
    /// it writes there, and one that starts from a trimmed file can't take in
    /// changes made beside the trim until the folder brings them.
    #[test]
    fn devices_end_alike_over_both_paths(acts in prop::collection::vec(act(), 1..40)) {
        let pairs = [(0, 1), (2, 1), (2, 0)];
        let mut world = World::new(3);
        // A device whose file is the only one in the folder trims it to its
        // newest version, so each has put its own there first, as devices
        // that share a history have.
        for n in [0, 1, 2, 0, 1, 2] {
            world.round(n);
        }
        let mut links: Vec<Link> =
            pairs.iter().map(|(a, b)| Link::open(&world, *a, *b)).collect();
        let mut tabs = Vec::new();
        let mut closed = Vec::new();
        let foldered = acts.iter().any(|act| matches!(act, Act::Round(_)));
        for act in acts {
            match act {
                Act::Add(n) => {
                    let next = 100 + tabs.len() as u128;
                    tabs.push(world.add(n, next));
                }
                Act::Rename(n, t) if !tabs.is_empty() => {
                    let name = format!("N{}", world.now);
                    world.rename(n, tabs[t % tabs.len()], &name);
                }
                Act::Close(n, t) if !tabs.is_empty() => {
                    let tab = tabs[t % tabs.len()];
                    if world.holds(n, tab) {
                        world.close(n, tab);
                        world.pass(n, Target::Profile);
                        if !world.holds(n, tab) {
                            closed.push(tab);
                        }
                    }
                }
                Act::Rename(..) | Act::Close(..) => {}
                Act::Pass(n) => world.pass(n, Target::Profile),
                Act::Round(n) => world.round(n),
                Act::Carry(n) => {
                    links[n].step(&mut world, 700);
                }
                // What was on its way is lost.
                Act::Drop(n) => links[n] = Link::open(&world, pairs[n].0, pairs[n].1),
                Act::Restart(n) => {
                    world.restart(n);
                    for (link, (a, b)) in links.iter_mut().zip(pairs) {
                        if a == n || b == n {
                            *link = Link::open(&world, a, b);
                        }
                    }
                }
            }
        }
        for n in 0..3 {
            world.pass(n, Target::Profile);
        }
        for _ in 0..3 {
            if foldered {
                for n in 0..3 {
                    world.round(n);
                }
            }
            for link in &mut links {
                link.settle(&mut world);
            }
        }
        world.assert_same();
        for tab in closed {
            prop_assert!(!world.holds(0, tab));
        }
    }

    #[test]
    fn no_bytes_from_a_stranger_do_more_than_end_the_connection(
        bytes in prop::collection::vec(any::<u8>(), 0..400),
        framed_first in any::<bool>(),
    ) {
        let world = World::new(1);
        let mut b = Connection::new(&world.key, dev_b(), false, 0).unwrap();
        let bytes = if framed_first { [&[0, 48][..], &bytes].concat() } else { bytes };
        let _ = b.receive(&world.key, &bytes, &mut [], 0);
        prop_assert!(b.take_output().is_empty());
        prop_assert_eq!(b.other(), None);
    }

    /// A place of any shape is taken or ends the connection, and never more.
    #[test]
    fn no_place_from_a_holder_of_the_key_panics(
        places in prop::collection::vec(
            (".{0,40}", ".{0,200}", any::<f64>(), prop::option::of((".{0,300}", ".{0,40}", ".{0,40}")), any::<u64>()),
            0..60,
        ),
    ) {
        let world = World::new(1);
        let (mut raw, mut b) = greeted(&world);
        let places: Vec<Place> = places
            .into_iter()
            .map(|(tab, url, at, quote, age)| Place {
                tab,
                url,
                at,
                device: String::new(),
                quote: quote.map(|(exact, prefix, suffix)| Quote { exact, prefix, suffix }),
                age,
            })
            .collect();
        let body = serde_json::to_vec(&places).unwrap_or_default();
        let sealed = raw.seal(&[&[1, 7], &body[..]].concat());
        if b.receive(&world.key, &sealed, &mut [], 0).is_ok() {
            prop_assert!(b.take_places().iter().all(|place| (0.0..=1.0).contains(&place.at)));
        }
    }

    /// A build with a bug in it holds the key too.
    #[test]
    fn no_message_from_a_holder_of_the_key_panics(
        messages in prop::collection::vec((0..8u8, prop::collection::vec(any::<u8>(), 0..200)), 1..8),
    ) {
        let mut world = World::new(1);
        let (mut raw, mut b) = Raw::open(&world);
        let hello = [&[1, 1], HELLO.as_bytes()].concat();
        b.receive(&world.key, &raw.seal(&hello), &mut [], 0).unwrap();
        for (kind, body) in messages {
            let sealed = raw.seal(&[&[1, kind], &body[..]].concat());
            let device = &mut world.devices[0];
            if b.receive(&world.key, &sealed, &mut [(WS, &mut device.copies)], 0).is_err() {
                break;
            }
        }
        world.pass(0, Target::Profile);
    }
}
