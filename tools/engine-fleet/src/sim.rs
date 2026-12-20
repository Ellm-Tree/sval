// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! A fleet driven one step at a time, each device on a clock that may be off
//! by any amount, with a record of every act and of what each device held
//! after it. Once every device has moved to Loro, [`Fleet::finish`] judges
//! the state the fleet settles on against that record.
//!
//! What the shipped release does to its own files before a device moves is
//! behaviour users already have, the clock-skew resurrection among it. The
//! record tells those cases apart, and [`Ledger`] counts each kind that
//! [`Fleet::finish`] does not hold against Loro or the bridge.

use std::collections::{BTreeMap, BTreeSet};

use crate::{Device, Folder, Held, NewDevice, OldDevice, Uuid, WORKSPACE};

/// Real time when a fleet starts: 2027-01-15.
pub const REAL_START: u64 = 1_800_000_000_000;

/// How far real time moves on at each step.
pub const STEP: u64 = 1_000;

pub const SECOND: i64 = 1_000;
pub const DAY: i64 = 24 * 60 * 60 * SECOND;
pub const YEAR: i64 = 365 * DAY;

/// What a device's clock reads.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Clock {
    /// Real time moved by this many milliseconds, held at zero.
    Off(i64),
    /// This reading, whatever the real time.
    Fixed(u64),
}

impl Clock {
    pub fn read(self, real: u64) -> u64 {
        match self {
            Clock::Off(off) => {
                (i128::from(real) + i128::from(off)).clamp(0, i128::from(u64::MAX)) as u64
            }
            Clock::Fixed(at) => at,
        }
    }
}

/// How many cases of each kind [`Fleet::finish`] judged allowed because
/// the shipped release decided them, among devices on the shipped release,
/// before Loro held what they decided.
pub type Ledger = BTreeMap<&'static str, usize>;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum What {
    Open,
    Close,
    Edit,
}

struct Act {
    device: usize,
    /// The device's clock reading when it acted.
    stamp: u64,
    /// Whether the device's profile held its move to Loro when it acted.
    loro: bool,
    /// Whether, for a close on the shipped release, the device's watermark
    /// of some other device that wrote to the node fell short of that
    /// write, so the old format's absence rule never closes the node on
    /// it.
    behind: bool,
    /// The acts the device's state reflected when it acted.
    knows: BTreeSet<usize>,
    /// Whether a crash, or a reinstall, came before the act was kept, so it
    /// may never have happened.
    unsure: bool,
    /// Whether the act is a close on the shipped release that the shipped
    /// release forgets at the device's next start: its profile's file never
    /// held the node or the watermark that covers it, and the folder's
    /// files bring the node back.
    forgotten: bool,
    /// Whether the act is a close on the shipped release that the shipped
    /// release undid on the device that made it, before it moved.
    undone: bool,
    /// Whether this build made the act before its move committed: its
    /// passes run the old format's code, as the shipped release would, on a
    /// device the shipped release's rerun ([`Fleet::left_to_rc14`]) leaves
    /// out.
    pre_commit: bool,
    /// Whether the device's clock read at least a day behind a reading it
    /// gave before.
    set_back: bool,
    /// Whether the device's clock read what it read before: a clock that
    /// stands still.
    stood_still: bool,
    /// Whether the act is one the shipped release wrote into its file in
    /// the folder. Started again from a profile that never kept such a
    /// close, the device holds the node until its next pass over the
    /// folder takes the close back from that file, so only a look after
    /// that pass says it undid the close.
    published: bool,
    /// Whether the act is such a published close that a crash lost from
    /// the device's profile before the device updated with no pass over
    /// the folder between: the move begins from the profile, which holds
    /// the node, and reads the device's own file in the folder as older
    /// than it.
    lost_before_update: bool,
}

/// A device's loss of a node it held, between two looks at it.
struct Loss {
    /// The device's own close, when that is what removed it.
    own: Option<usize>,
}

#[derive(Default)]
struct Life {
    names: BTreeSet<String>,
    open: Option<usize>,
    closes: Vec<usize>,
    /// Opens and edits made on the shipped release.
    old_writes: Vec<usize>,
    /// The last open or edit made in Loro.
    last_loro_write: Option<usize>,
    /// Losses on a device whose profile held its move.
    loro_losses: Vec<Loss>,
    /// Some device whose profile held its move has held it.
    reached_loro: bool,
    /// How many acts the fleet had made when a device on the shipped
    /// release last lost it with no close of its own, before any device in
    /// Loro held it.
    old_loss: Option<usize>,
    /// The device that lost it so was installed again and then crashed,
    /// both before the loss.
    old_loss_after_reinstall_and_crash: bool,
    /// A device on the shipped release lost it with no close of its own,
    /// after a device in Loro held it: the bridge reads that device's file
    /// as its close.
    old_loss_after_loro: bool,
    /// A device in Loro held it again after losing it.
    returned: bool,
    /// The shipped release, installed again under the id that held it, did
    /// not take it back from its own file at its next pass over the folder,
    /// and wrote that file without it: a loss at its source, which the
    /// bridge reads as the shipped release's own close.
    not_taken_back: bool,
    /// The last write on the shipped release stamped no later than a
    /// watermark a file already held for its writer, a clock having gone
    /// back.
    covered_at_birth: Option<usize>,
    /// How many acts the fleet had made when the shipped release, started
    /// again after a crash, passed over the folder without taking it back
    /// from its own file there, and wrote that file without it.
    not_taken_back_after_crash: Option<usize>,
    /// A write on the shipped release stamped it before its writer's copy
    /// began, a clock having gone back past that: the old format's
    /// `began_at` reads it as one of the id's earlier writes, which no old
    /// view's absence closes.
    before_began: bool,
    /// A device held it, never having passed over the folder, when it was
    /// installed again: it may have been nowhere else.
    unshared_at_reinstall: bool,
    /// The shipped release opened it and wrote it into its own file in the
    /// folder, a crash lost it from the profile, and the device updated
    /// before any pass over the folder took it back: the move begins from
    /// the profile, which never held it.
    lost_to_a_crash_before_update: bool,
}

struct Member {
    device: Device,
    number: u8,
    clock: Clock,
    /// Acts made since the device last wrote its profile.
    unkept: Vec<usize>,
    /// Acts made since the device last passed over the folder.
    unshared: Vec<usize>,
    knows: BTreeSet<usize>,
    /// The nodes the device held when last looked at, and whether its
    /// profile held its move then.
    last: Option<(BTreeSet<Uuid>, bool)>,
    /// The nodes the device lost while in Loro.
    lost: BTreeSet<Uuid>,
    /// Nodes the device wrote or took in on the shipped release that no
    /// profile pass since found in its document, so its profile's file may
    /// never have held them or the watermark that covers them.
    unflushed: BTreeSet<Uuid>,
    /// The clock reading at the device's first pass on the shipped release
    /// since it was last installed: the old format's `began_at`.
    began: Option<u64>,
    /// Whether the device has written its `.json` file in the folder since
    /// it was last installed.
    shared_since_install: bool,
    /// Whether the device has passed over the folder since it last started.
    shared_since_start: bool,
    /// The newest reading the device's clock has given.
    newest: u64,
    /// Whether the device's last reading was at least a day behind one it
    /// gave before: its clock was set back.
    set_back: bool,
    /// Whether the device crashed since it was last installed again.
    crashed_since_reinstall: bool,
    /// Whether the device's last reading equalled its newest before it.
    stood_still: bool,
    /// The newest time the device passed over a file of its own on the
    /// shipped release: no watermark for it, its own included, runs past
    /// this.
    published: Option<u64>,
    /// Nodes the device held before it was last installed again on the
    /// shipped release, until its next pass over the folder, which takes
    /// them back from its own file there.
    reinstalled_from: BTreeSet<Uuid>,
    /// How many acts the fleet had made at each time the device was
    /// installed again on the shipped release.
    reinstalls: Vec<usize>,
    /// Nodes of `unflushed` when the device last started again without
    /// keeping anything: its own file in the folder holds them newer than
    /// its profile's, and its next pass over the folder takes them back.
    folder_newer: BTreeSet<Uuid>,
}

/// Devices sharing one folder, and the record of what they did.
pub struct Fleet {
    folder: Folder,
    members: Vec<Member>,
    real: u64,
    next_node: u128,
    sessions: u64,
    acts: Vec<Act>,
    lives: BTreeMap<Uuid, Life>,
    /// The acts each device's `.json` file in the folder reflects.
    json_shows: BTreeMap<usize, BTreeSet<usize>>,
    /// The acts each device's `.loro` file in the folder reflects.
    loro_shows: BTreeMap<usize, BTreeSet<usize>>,
    /// Whether devices on this build have timer time, which is
    /// real time.
    timer_now: bool,
    /// What the devices on the shipped release lose among themselves when
    /// left to it ([`Fleet::left_to_rc14`]), worked out at each update, each
    /// with how many acts the fleet had made when it last lost it so.
    left_to_rc14: BTreeMap<Uuid, usize>,
    /// What those devices hold when left to the shipped release, each with
    /// how many acts the fleet had made when it last held it so.
    kept_by_rc14: BTreeMap<Uuid, usize>,
    /// What those devices lack when left to the shipped release, each with
    /// how many acts the fleet had made when it last lacked it so.
    lacked_by_rc14: BTreeMap<Uuid, usize>,
}

impl Default for Fleet {
    fn default() -> Self {
        Self::new()
    }
}

impl Fleet {
    pub fn new() -> Self {
        Fleet {
            folder: Folder::new(),
            members: Vec::new(),
            real: REAL_START,
            next_node: 0x1000,
            sessions: 0,
            acts: Vec::new(),
            lives: BTreeMap::new(),
            json_shows: BTreeMap::new(),
            loro_shows: BTreeMap::new(),
            timer_now: false,
            left_to_rc14: BTreeMap::new(),
            kept_by_rc14: BTreeMap::new(),
            lacked_by_rc14: BTreeMap::new(),
        }
    }

    /// A fleet whose real time starts at `real`.
    pub fn starting_at(real: u64) -> Self {
        Fleet {
            real,
            ..Self::new()
        }
    }

    /// Gives every device on this build timer time from here on.
    pub fn give_timer_now(&mut self) {
        self.timer_now = true;
    }

    pub fn folder(&self) -> &Folder {
        &self.folder
    }

    /// Adds a device on the shipped release and runs the profile pass a
    /// host's start begins with. The first device holds [`WORKSPACE`];
    /// every later one starts empty and takes it from the folder, as a
    /// device joining a folder does, so no two devices make one node.
    pub fn add_old(&mut self, clock: Clock) -> usize {
        let number = self.members.len() as u8 + 1;
        let device = if self.members.is_empty() {
            OldDevice::new(&self.folder, number)
        } else {
            OldDevice::resume(&self.folder, number)
        };
        self.add(device.into(), number, clock)
    }

    /// [`Fleet::add_old`] for a device that makes [`WORKSPACE`] itself,
    /// as the first one does, under that one id.
    pub fn add_old_holding_workspace(&mut self, clock: Clock) -> usize {
        let number = self.members.len() as u8 + 1;
        let device = OldDevice::new(&self.folder, number).into();
        self.add(device, number, clock)
    }

    /// Adds a device on this build with no data, so it starts in Loro and
    /// takes [`WORKSPACE`] from the folder, and runs the profile pass a
    /// host's start begins with.
    pub fn add_born_in_loro(&mut self, clock: Clock) -> usize {
        let number = self.members.len() as u8 + 1;
        let peer = self.next_peer(number);
        let device = NewDevice::resume_moving_with_peer(&self.folder, number, peer).into();
        self.add(device, number, clock)
    }

    fn add(&mut self, device: Device, number: u8, clock: Clock) -> usize {
        self.members.push(Member {
            device,
            number,
            clock,
            unkept: Vec::new(),
            unshared: Vec::new(),
            knows: BTreeSet::new(),
            last: None,
            lost: BTreeSet::new(),
            unflushed: BTreeSet::new(),
            began: None,
            shared_since_install: false,
            shared_since_start: false,
            newest: 0,
            set_back: false,
            crashed_since_reinstall: false,
            stood_still: false,
            published: None,
            reinstalled_from: BTreeSet::new(),
            reinstalls: Vec::new(),
            folder_newer: BTreeSet::new(),
        });
        let at = self.members.len() - 1;
        self.look(at, None);
        self.sync_profile(at);
        at
    }

    fn next_peer(&mut self, number: u8) -> u64 {
        self.sessions += 1;
        (u64::from(number) << 48) | self.sessions
    }

    pub fn len(&self) -> usize {
        self.members.len()
    }

    pub fn is_empty(&self) -> bool {
        self.members.is_empty()
    }

    pub fn device(&self, at: usize) -> &Device {
        &self.members[at].device
    }

    /// The nodes device `at` holds.
    pub fn held(&self, at: usize) -> BTreeMap<Uuid, Held> {
        self.members[at].device.nodes()
    }

    pub fn set_clock(&mut self, at: usize, clock: Clock) {
        self.members[at].clock = clock;
    }

    /// Moves real time on by `ms`.
    pub fn wait(&mut self, ms: u64) {
        self.real += ms;
    }

    /// Device `at`'s clock reading now.
    fn reading(&mut self, at: usize) -> u64 {
        let member = &mut self.members[at];
        if self.timer_now && matches!(member.device, Device::New(_)) {
            member.device.set_timer_now(Some(self.real));
        }
        let now = member.clock.read(self.real);
        member.set_back = now.saturating_add(DAY as u64) <= member.newest;
        member.stood_still = now == member.newest;
        member.newest = member.newest.max(now);
        now
    }

    fn act(&mut self, at: usize, node: Uuid, what: What, behind: bool, stamp: u64) -> usize {
        let member = &self.members[at];
        let loro = member.device.on_loro();
        let forgotten = !loro && what == What::Close && member.folder_newer.contains(&node);
        let pre_commit = !loro && matches!(member.device, Device::New(_));
        let set_back = member.set_back;
        let stood_still = member.stood_still;
        let id = self.acts.len();
        self.acts.push(Act {
            device: at,
            pre_commit,
            set_back,
            stood_still,
            loro,
            stamp,
            behind,
            knows: member.knows.clone(),
            unsure: false,
            forgotten,
            undone: false,
            published: false,
            lost_before_update: false,
        });
        let member = &mut self.members[at];
        member.knows.insert(id);
        member.unkept.push(id);
        member.unshared.push(id);
        if !loro && what != What::Close {
            member.unflushed.insert(node);
        }
        let life = self.lives.entry(node).or_default();
        match what {
            What::Open => life.open = Some(id),
            What::Close => life.closes.push(id),
            What::Edit => {}
        }
        if loro && what != What::Close {
            life.last_loro_write = Some(id);
        }
        if !loro && what != What::Close {
            life.old_writes.push(id);
            // A watermark a file already holds for the writer covers this
            // write, so the old format's absence rule can drop it wherever
            // the node is missing.
            if self.members[at]
                .published
                .is_some_and(|published| stamp <= published)
            {
                life.covered_at_birth = Some(id);
            }
            if self.members[at].began.is_some_and(|began| stamp <= began) {
                life.before_began = true;
            }
        }
        id
    }

    fn new_node(&mut self) -> Uuid {
        self.next_node += 1;
        Uuid::from_u128(self.next_node)
    }

    /// Opens a tab on device `at` under `parent`, if the device holds it.
    pub fn open_tab(&mut self, at: usize, parent: Uuid) -> Option<Uuid> {
        self.real += STEP;
        let parent_held = self.held(at).get(&parent).is_some_and(|held| !held.tab);
        if !parent_held {
            return None;
        }
        let id = self.new_node();
        let now = self.reading(at);
        self.members[at].device.open_tab(id, parent, now);
        self.lives.entry(id).or_default().names.insert("Tab".into());
        self.act(at, id, What::Open, false, now);
        self.look(at, None);
        Some(id)
    }

    /// Opens a group on device `at` in [`WORKSPACE`], if the device holds
    /// it.
    pub fn open_group(&mut self, at: usize) -> Option<Uuid> {
        self.real += STEP;
        if !self.held(at).contains_key(&WORKSPACE) {
            return None;
        }
        let id = self.new_node();
        let now = self.reading(at);
        self.members[at].device.open_group(id, now);
        self.lives
            .entry(id)
            .or_default()
            .names
            .insert("Group".into());
        self.act(at, id, What::Open, false, now);
        self.look(at, None);
        Some(id)
    }

    /// Opens `id` again on device `at` under `parent` with no act on
    /// record, as a defect that brought a node back would: the judging must
    /// fail on it.
    pub fn bring_back_unrecorded(&mut self, at: usize, id: Uuid, parent: Uuid) {
        self.real += STEP;
        let now = self.reading(at);
        self.members[at].device.open_tab(id, parent, now);
    }

    /// Closes `id` on device `at` with no act on record, as a defect that
    /// lost a node would: the judging must fail on it.
    pub fn drop_unrecorded(&mut self, at: usize, id: Uuid) {
        self.real += STEP;
        self.members[at].device.close(id);
    }

    /// Closes `id` on device `at`, and with it every node under it there.
    pub fn close(&mut self, at: usize, id: Uuid) -> bool {
        self.real += STEP;
        let held = self.held(at);
        if id == WORKSPACE || !held.contains_key(&id) {
            return false;
        }
        let mut doomed = vec![id];
        let mut i = 0;
        while i < doomed.len() {
            let parent = doomed[i];
            doomed.extend(
                held.iter()
                    .filter(|(child, node)| node.parent == Some(parent) && !doomed.contains(child))
                    .map(|(child, _)| *child)
                    .collect::<Vec<_>>(),
            );
            i += 1;
        }
        let now = self.reading(at);
        let device = &self.members[at].device;
        let old = !device.on_loro();
        // The device's own watermark is the time it next writes, so its
        // own write stamped later than its clock reads now is one its
        // absence never covers either.
        let ahead_of_itself = |node: &Uuid| {
            self.lives.get(node).is_some_and(|life| {
                life.old_writes
                    .iter()
                    .any(|write| self.acts[*write].device == at && self.acts[*write].stamp > now)
            })
        };
        let behind: Vec<bool> = doomed
            .iter()
            .map(|node| old && (device.misses_a_write_to(*node) || ahead_of_itself(node)))
            .collect();
        self.members[at].device.close(id);
        let mut own = BTreeMap::new();
        for (node, behind) in doomed.into_iter().zip(behind) {
            own.insert(node, self.act(at, node, What::Close, behind, now));
        }
        self.look(at, Some(&own));
        true
    }

    pub fn rename(&mut self, at: usize, id: Uuid, name: &str) -> bool {
        self.real += STEP;
        if id == WORKSPACE || !self.held(at).contains_key(&id) {
            return false;
        }
        let now = self.reading(at);
        self.members[at].device.rename(id, name, now);
        self.lives
            .entry(id)
            .or_default()
            .names
            .insert(name.to_string());
        self.act(at, id, What::Edit, false, now);
        self.look(at, None);
        true
    }

    pub fn move_to(&mut self, at: usize, id: Uuid, parent: Uuid) -> bool {
        self.real += STEP;
        if id == WORKSPACE {
            return false;
        }
        let now = self.reading(at);
        if !self.members[at].device.try_move_to(id, parent, now) {
            return false;
        }
        self.act(at, id, What::Edit, false, now);
        self.look(at, None);
        true
    }

    pub fn pin(&mut self, at: usize, id: Uuid) -> bool {
        self.real += STEP;
        if id == WORKSPACE || !self.held(at).contains_key(&id) {
            return false;
        }
        let now = self.reading(at);
        self.members[at].device.toggle_pin(id, now);
        self.act(at, id, What::Edit, false, now);
        self.look(at, None);
        true
    }

    /// One pass over device `at`'s profile, which keeps what the device did
    /// before it.
    pub fn sync_profile(&mut self, at: usize) {
        self.real += STEP;
        let now = self.reading(at);
        let member = &mut self.members[at];
        member.device.sync_profile(now);
        member.unkept.clear();
        if let Device::Old(_) = member.device {
            // The old format's `began_at` is never `0`, which reads as
            // unknown.
            member.began.get_or_insert(now.max(1));
        }
        if !member.device.on_loro() {
            member.published = Some(member.published.map_or(now, |was| was.max(now)));
        }
        if !member.device.on_loro() {
            let held = member.device.nodes();
            member.unflushed.retain(|node| !held.contains_key(node));
        }
        self.look(at, None);
    }

    /// One pass over the shared folder by device `at`.
    pub fn sync_shared(&mut self, at: usize) {
        self.real += STEP;
        let now = self.reading(at);
        let shared = self.folder.shared();
        let reads_loro = matches!(self.members[at].device, Device::New(_));
        let mut learnt = BTreeSet::new();
        let mut learnt_in_loro = BTreeSet::new();
        for (peer, member) in self.members.iter().enumerate() {
            if peer == at {
                continue;
            }
            if shared.shows_old_json_of(member.number)
                && let Some(acts) = self.json_shows.get(&peer)
            {
                learnt.extend(acts.iter().copied());
            }
            if shared.shows_loro_of(member.number)
                && let Some(acts) = self.loro_shows.get(&peer)
            {
                learnt_in_loro.extend(acts.iter().copied());
            }
        }
        let before = self.members[at].device.nodes();
        let json_before = shared.json_of(self.members[at].number);
        let loro_before = shared.loro_bytes_of(self.members[at].number);
        self.members[at].device.sync_shared(now);
        // A pass that leaves the move uncommitted or waiting ran the old
        // format's, which reads the `.json` files alone.
        let device = &self.members[at].device;
        if device.on_loro() && !device.waits_to_meet_folder() {
            learnt.extend(learnt_in_loro);
        }
        self.members[at].knows.extend(learnt);
        // A device on this build writes its `.json` file in the old format
        // only while its move waits to meet the folder; one on the shipped
        // release, every pass, though its bytes may not change. The stub a
        // moved device writes there carries no act.
        let writes_json = (!reads_loro || shared.json_of(self.members[at].number) != json_before)
            && shared.has_old_json_of(self.members[at].number);
        let writes_loro = shared.loro_bytes_of(self.members[at].number) != loro_before;
        // What a device in Loro publishes reaches the others whatever it
        // keeps in its profile, so a crash after it can't undo it.
        if reads_loro && (writes_loro || writes_json) {
            let acts = &self.acts;
            self.members[at].unkept.retain(|act| !acts[*act].loro);
        }
        // What the shipped release wrote into its file in the folder
        // happened, whatever its profile keeps: the folder brings an open
        // back, and the other devices take a close from it.
        if !reads_loro && writes_json {
            for act in std::mem::take(&mut self.members[at].unkept) {
                self.acts[act].published = true;
            }
        }
        self.members[at].shared_since_start = true;
        self.members[at].unshared.clear();
        if let Device::Old(_) = self.members[at].device {
            let held = self.members[at].device.nodes();
            let taken: Vec<Uuid> = held
                .keys()
                .filter(|node| !before.contains_key(node))
                .copied()
                .collect();
            self.members[at].unflushed.extend(taken);
            // What the shipped release, started again after a crash, did
            // not take back here from its own file, it lost.
            let acts_made = self.acts.len();
            for node in std::mem::take(&mut self.members[at].folder_newer) {
                let life = self.lives.entry(node).or_default();
                let closed_here = life
                    .closes
                    .iter()
                    .any(|close| self.acts[*close].device == at);
                if !held.contains_key(&node) && !closed_here {
                    life.not_taken_back_after_crash = Some(acts_made);
                }
            }
            // What the shipped release did not take back here, it lost.
            for node in std::mem::take(&mut self.members[at].reinstalled_from) {
                let life = self.lives.entry(node).or_default();
                let closed_here = life
                    .closes
                    .iter()
                    .any(|close| self.acts[*close].device == at);
                if !held.contains_key(&node) && !closed_here {
                    life.not_taken_back = true;
                }
            }
        }
        let knows = self.members[at].knows.clone();
        if shared.has_loro_of(self.members[at].number) {
            self.loro_shows.insert(at, knows.clone());
        }
        if writes_json {
            self.json_shows.insert(at, knows);
            let member = &mut self.members[at];
            member.published = Some(member.published.map_or(now, |was| was.max(now)));
            member.shared_since_install = true;
        }
        self.look(at, None);
    }

    /// A host's whole pass: profile, shared, profile.
    pub fn round(&mut self, at: usize) {
        self.sync_profile(at);
        self.sync_shared(at);
        self.sync_profile(at);
        self.members[at].folder_newer.clear();
    }

    /// Quits device `at`, which keeps its document in its profile as it
    /// quits, and starts this build on it, with the profile pass a host's
    /// start begins with.
    pub fn update(&mut self, at: usize) -> bool {
        if !matches!(self.members[at].device, Device::Old(_)) {
            return false;
        }
        self.sync_profile(at);
        // What the shipped release, left to itself from here, would lose
        // is its own doing, whatever the update then does.
        let (lost, kept) = self.left_to_rc14();
        let acts = self.acts.len();
        for node in lost {
            self.left_to_rc14.insert(node, acts);
        }
        for node in self.lives.keys() {
            if !kept.contains(node) {
                self.lacked_by_rc14.insert(*node, acts);
            }
        }
        for node in kept {
            self.kept_by_rc14.insert(node, acts);
        }
        let held = self.held(at);
        let unflushed = std::mem::take(&mut self.members[at].unflushed);
        for (node, life) in &self.lives {
            if held.contains_key(node) || !unflushed.contains(node) {
                continue;
            }
            for close in &life.closes {
                if self.acts[*close].device == at {
                    self.acts[*close].forgotten = true;
                }
            }
        }
        if !self.members[at].shared_since_start {
            for (node, life) in &self.lives {
                if !held.contains_key(node) {
                    continue;
                }
                for close in &life.closes {
                    let act = &mut self.acts[*close];
                    if act.device == at && act.published {
                        act.lost_before_update = true;
                    }
                }
            }
        }
        for node in &self.members[at].folder_newer {
            let Some(life) = self.lives.get_mut(node) else {
                continue;
            };
            let opened_here = life.open.is_some_and(|open| self.acts[open].device == at);
            if opened_here && !held.contains_key(node) {
                life.lost_to_a_crash_before_update = true;
            }
        }
        self.members[at].reinstalled_from.clear();
        let peer = self.next_peer(self.members[at].number);
        self.members[at].device.update_to_loro_with_peer(peer);
        self.sync_profile(at);
        true
    }

    /// Stops device `at` without its keeping anything, and starts it again,
    /// with the profile pass a host's start begins with.
    pub fn crash(&mut self, at: usize) {
        for act in std::mem::take(&mut self.members[at].unkept) {
            self.acts[act].unsure = true;
        }
        let member = &mut self.members[at];
        member.crashed_since_reinstall = true;
        if !member.device.on_loro() {
            let newer = member.unflushed.clone();
            member.folder_newer.extend(newer);
        }
        let peer = self.next_peer(self.members[at].number);
        self.members[at].device.restart(peer);
        self.start_again(at);
    }

    /// Deletes the app on device `at`, which is on the shipped release, and
    /// installs it again: its profile is gone, its device id kept, as an
    /// iPhone keeps it in the keychain. What it did since it last passed
    /// over the folder may never have happened. Returns whether the device
    /// was on the shipped release.
    pub fn reinstall(&mut self, at: usize) -> bool {
        let Device::Old(_) = self.members[at].device else {
            return false;
        };
        for act in std::mem::take(&mut self.members[at].unshared) {
            self.acts[act].unsure = true;
        }
        let number = self.members[at].number;
        self.folder.profile(number).clear();
        let held: BTreeSet<Uuid> = self.held(at).into_keys().collect();
        // A device that never passed over the folder kept nothing there.
        if !self.members[at].shared_since_install {
            for node in &held {
                self.lives.entry(*node).or_default().unshared_at_reinstall = true;
            }
        }
        let member = &mut self.members[at];
        member.reinstalled_from.extend(held);
        member.reinstalls.push(self.acts.len());
        member.crashed_since_reinstall = false;
        member.device = OldDevice::resume(&self.folder, number).into();
        member.unkept.clear();
        member.unflushed.clear();
        member.folder_newer.clear();
        member.knows.clear();
        member.began = None;
        member.shared_since_install = false;
        self.start_again(at);
        true
    }

    /// What a device that starts again holds lacks what it never kept,
    /// which is no loss: a later pass may bring it back from the device's
    /// own file in the folder. It may also hold for a pass what its last
    /// shared pass closed and its profile never took. The state the fleet
    /// settles on is judged all the same.
    fn start_again(&mut self, at: usize) {
        self.members[at].shared_since_start = false;
        self.members[at].last = None;
        self.members[at].lost.clear();
        self.sync_profile(at);
    }

    /// Looks at what device `at` holds, and records each node it held when
    /// last looked at and lacks now. `own` maps each node the step's own
    /// close removed to that close.
    fn look(&mut self, at: usize, own: Option<&BTreeMap<Uuid, usize>>) {
        let member = &mut self.members[at];
        let loro = member.device.on_loro();
        let shared_since_start = member.shared_since_start;
        let reinstalled_and_crashed =
            !member.reinstalls.is_empty() && member.crashed_since_reinstall;
        let now: BTreeSet<Uuid> = member.device.nodes().into_keys().collect();
        // A device on this build holds nothing until a pass reads its
        // profile back, which the backup pass of a move does not.
        if now.is_empty() && matches!(member.device, Device::New(_)) && !loro {
            return;
        }
        let acts_made = self.acts.len();
        if let Some((last, _)) = &member.last {
            for lost in last.difference(&now) {
                let own = own.and_then(|own| own.get(lost)).copied();
                let life = self.lives.entry(*lost).or_default();
                // A pass that commits the move runs this build's code, the
                // old format's first, so what it drops is this build's loss.
                if loro {
                    life.loro_losses.push(Loss { own });
                    member.lost.insert(*lost);
                } else if own.is_none() {
                    if life.reached_loro {
                        life.old_loss_after_loro = true;
                    } else {
                        life.old_loss = Some(acts_made);
                        life.old_loss_after_reinstall_and_crash = reinstalled_and_crashed;
                    }
                }
            }
        }
        for held in &now {
            let life = self.lives.entry(*held).or_default();
            if loro {
                life.reached_loro = true;
            } else {
                // The shipped release took back, on the device that made
                // it, a close it made there.
                for close in &life.closes {
                    let act = &mut self.acts[*close];
                    if act.device == at && !act.loro && (!act.published || shared_since_start) {
                        act.undone = true;
                    }
                }
            }
        }
        if loro {
            for back in now.intersection(&member.lost) {
                self.lives.entry(*back).or_default().returned = true;
            }
            member.lost.retain(|id| !now.contains(id));
        }
        member.last = Some((now, loro));
    }

    /// Moves every device still on the shipped release to this build, syncs
    /// until the fleet settles, then twice more, and judges the state.
    pub fn finish(&mut self) -> Result<Ledger, String> {
        self.folder.shared().reveal();
        for at in 0..self.len() {
            if matches!(self.members[at].device, Device::Old(_)) {
                self.update(at);
            }
        }
        let mut settled = 0;
        let mut previous: Option<Vec<BTreeMap<Uuid, Held>>> = None;
        for _ in 0..16 {
            for at in 0..self.len() {
                self.round(at);
            }
            let all: Vec<_> = (0..self.len()).map(|at| self.held(at)).collect();
            let moved = (0..self.len()).all(|at| {
                self.members[at].device.on_loro()
                    && self.folder.shared().has_loro_of(self.members[at].number)
            });
            let same = all.windows(2).all(|pair| pair[0] == pair[1]);
            if moved && same && previous.as_ref() == Some(&all) {
                settled += 1;
                if settled == 2 {
                    break;
                }
            } else {
                settled = 0;
            }
            previous = Some(all);
        }
        if settled < 2 {
            let all: Vec<_> = (0..self.len()).map(|at| self.held(at)).collect();
            return Err(format!(
                "the fleet never settled: {}",
                describe_difference(&all)
            ));
        }
        self.check()
    }

    /// The nodes the devices on the shipped release hold now that they lose
    /// among themselves if none of them updates, and those they hold then:
    /// each starts again from
    /// its profile, as an update does, on a copy of the folder, and they
    /// sync with each other until they settle. What the shipped release
    /// does there, Loro and the bridge only carry on.
    fn left_to_rc14(&self) -> (BTreeSet<Uuid>, BTreeSet<Uuid>) {
        let folder = self.folder.copy();
        let mut old: Vec<(OldDevice, Clock)> = self
            .members
            .iter()
            .filter(|member| matches!(member.device, Device::Old(_)))
            .map(|member| (OldDevice::resume(&folder, member.number), member.clock))
            .collect();
        // What the shipped release holds now, in the devices' documents
        // and in their files in the folder, which a device that has never
        // synced takes in whole.
        let mut held = BTreeSet::new();
        let mut real = self.real;
        let mut reader = OldDevice::resume(&self.folder.copy(), u8::MAX);
        reader.sync_shared(real);
        held.extend(reader.nodes().into_keys());
        for (device, clock) in &mut old {
            real += STEP;
            device.sync_profile(clock.read(real));
            held.extend(device.nodes().into_keys());
        }
        for _ in 0..6 {
            for (device, clock) in &mut old {
                for shared in [false, true, false] {
                    real += STEP;
                    let now = clock.read(real);
                    if shared {
                        device.sync_shared(now);
                    } else {
                        device.sync_profile(now);
                    }
                }
            }
        }
        let kept: BTreeSet<Uuid> = old
            .iter()
            .flat_map(|(device, _)| device.nodes().into_keys())
            .collect();
        (held.difference(&kept).copied().collect(), kept)
    }

    /// Why the shipped release, among devices on it, decides whether the
    /// close `act` of a node with the record `life` holds, or `None` when
    /// Loro or the bridge must keep it.
    fn excuse(&self, id: Uuid, life: &Life, firm_loss: bool, close: usize) -> Option<&'static str> {
        let act = &self.acts[close];
        if act.loro {
            None
        } else if !firm_loss
            && self
                .kept_by_rc14
                .get(&id)
                .is_some_and(|after| *after > close)
        {
            Some("rc.14 left to itself keeps the node it closed open")
        } else if life.before_began {
            Some("rc.14 close of a node stamped before its writer's copy began")
        } else if act.undone {
            Some("rc.14 took the close back on its own device before it moved")
        } else if act.lost_before_update {
            Some("rc.14 close a crash lost just before an update")
        } else if act.forgotten {
            Some("rc.14 close its own restart forgets")
        } else if act.behind {
            Some("rc.14 close of a write its watermarks miss")
        } else if life
            .old_writes
            .iter()
            .any(|write| !act.knows.contains(write))
        {
            Some("rc.14 close beside an edit it never saw")
        } else if self.reinstalled_copy_lost_its_take_back(id, life, close) {
            Some("rc.14 installed again lost the take-back of its earlier close")
        } else {
            None
        }
    }

    /// Whether the shipped release close `close` of `id` is one a copy of
    /// its device, installed again on the shipped release after it, took
    /// back from the folder and then lost from its own bookkeeping: the
    /// move then reads the copy as never having held the node's writes,
    /// and keeps the node rather than risk closing the copy's own earlier
    /// nodes, its Workspace among them (spec, "Moving one device to Loro").
    /// It holds only when the shipped release left to itself after that
    /// install lacks the node, and every write to the node on the shipped
    /// release came before that install.
    fn reinstalled_copy_lost_its_take_back(&self, id: Uuid, life: &Life, close: usize) -> bool {
        let act = &self.acts[close];
        let Some(install) = self.members[act.device]
            .reinstalls
            .iter()
            .copied()
            .find(|install| *install > close)
        else {
            return false;
        };
        let written_before = life
            .open
            .iter()
            .chain(&life.old_writes)
            .all(|write| *write < install);
        let lacked_after = self
            .lacked_by_rc14
            .get(&id)
            .is_some_and(|at| *at >= install);
        !act.loro && written_before && lacked_after
    }

    /// Whether the shipped release left to itself, at an update once the
    /// fleet had made at least `since` acts, lacked `id`, with no write in
    /// Loro after that update: a loss the shipped release makes among its
    /// own devices, which nothing written in Loro since could undo.
    fn rc14_confirms_loss(&self, id: Uuid, life: &Life, since: usize) -> bool {
        self.lacked_by_rc14
            .get(&id)
            .is_some_and(|at| *at >= since && life.last_loro_write.is_none_or(|write| write < *at))
    }

    /// Whether the shipped release left to itself, at an update once the
    /// fleet had made at least `since` acts, kept `id`.
    fn rc14_keeps(&self, id: Uuid, since: usize) -> bool {
        self.kept_by_rc14.get(&id).is_some_and(|at| *at >= since)
    }

    /// Whether the write `write`, stamped no later than a watermark a file
    /// held for its writer, is one the shipped release drops: this build's
    /// before its move commits, whose pass is the old format's, or one the
    /// shipped release left to itself lacks after it. A close beats an
    /// edit, so an edit made in Loro since saves nothing the absence of an
    /// old view closes.
    fn covered_write_dropped(&self, id: Uuid, write: usize) -> bool {
        self.acts[write].pre_commit || self.lacked_by_rc14.get(&id).is_some_and(|at| *at > write)
    }

    fn check(&self) -> Result<Ledger, String> {
        let state = self.held(0);
        let mut ledger = Ledger::new();
        for (id, life) in &self.lives {
            let present = state.contains_key(id);
            let closes: Vec<usize> = life
                .closes
                .iter()
                .copied()
                .filter(|close| !self.acts[*close].unsure)
                .collect();
            let firm_loss = life
                .loro_losses
                .iter()
                .any(|loss| loss.own.is_none_or(|act| !self.acts[act].unsure));
            let back = life.returned || (firm_loss && present);
            // A close in Loro that a crash may have lost is one that never
            // happened: Loro published nothing of it.
            let maybe_closed = life.closes.iter().any(|close| !self.acts[*close].loro);
            if closes.is_empty() {
                let kind = if maybe_closed {
                    // Every close may never have happened.
                    (!present || back).then_some("close lost in a crash or reinstall")
                } else if present && !back {
                    None
                } else if life.unshared_at_reinstall
                    || life.lost_to_a_crash_before_update
                    || life.open.is_some_and(|open| self.acts[open].unsure)
                {
                    Some("open lost in a crash or reinstall")
                } else if life
                    .not_taken_back_after_crash
                    .is_some_and(|at| life.last_loro_write.is_none_or(|write| write < at))
                {
                    Some("rc.14 started again did not take back its own node")
                } else if life
                    .old_loss
                    .is_some_and(|since| self.rc14_confirms_loss(*id, life, since))
                {
                    Some("rc.14 lost a node among rc.14 devices before Loro held it")
                } else if life
                    .covered_at_birth
                    .is_some_and(|write| self.covered_write_dropped(*id, write))
                {
                    Some("rc.14 stamped a write below a watermark its files held")
                } else if life.old_loss_after_loro {
                    Some("rc.14 lost a node Loro held, and the bridge followed its file")
                } else if life.not_taken_back {
                    Some("rc.14 installed again did not take back its own node")
                } else if self
                    .left_to_rc14
                    .get(id)
                    .is_some_and(|lost| life.last_loro_write.is_none_or(|write| write < *lost))
                {
                    // Only a loss after every write made in Loro: what
                    // Loro wrote since, Loro must keep.
                    Some("rc.14 left to itself loses the node")
                } else if life.covered_at_birth.is_some_and(|write| {
                    self.acts[write].set_back && self.rc14_keeps(*id, write + 1)
                }) {
                    // Known differences from the shipped release, which
                    // keeps the node where the move loses it: each needs a
                    // device on the shipped release whose clock went back
                    // a day or more or stood still, or a copy of one
                    // installed again that then crashed.
                    Some(
                        "the move closed a write by a clock set back a day or more, which rc.14 keeps",
                    )
                } else if life.covered_at_birth.is_some_and(|write| {
                    self.acts[write].stood_still && self.rc14_keeps(*id, write + 1)
                }) {
                    Some("the move closed a write by a clock that stood still, which rc.14 keeps")
                } else if life.old_loss.is_some_and(|since| {
                    life.old_loss_after_reinstall_and_crash && self.rc14_keeps(*id, since)
                }) {
                    Some("rc.14 installed again and crashed lost a node rc.14 alone keeps")
                } else if present {
                    return Err(format!("{id}, which no device closed, went and came back"));
                } else {
                    return Err(format!("{id} was never closed and is gone"));
                };
                if let Some(kind) = kind {
                    *ledger.entry(kind).or_default() += 1;
                }
                continue;
            }
            if !present && !back {
                continue;
            }
            let mut excuses = Vec::new();
            for close in &closes {
                let act = &self.acts[*close];
                match self.excuse(*id, life, firm_loss, *close) {
                    Some(kind) => excuses.push(kind),
                    None if act.loro => {
                        return Err(format!(
                            "{id} came back though device {} closed it in Loro",
                            act.device + 1
                        ));
                    }
                    None => {
                        return Err(format!(
                            "{id} came back though device {} closed it on the shipped \
                             release, beside no edit it missed, covering every write",
                            act.device + 1
                        ));
                    }
                }
            }
            *ledger.entry(excuses[0]).or_default() += 1;
        }
        // The shipped release's repair leaves a node with no Workspace to go
        // to hanging from nothing, so a tab may only when every Workspace
        // went in a way judged above.
        if let Err(failure) = check_tree(&state) {
            let no_workspace = !state.values().any(|held| held.workspace);
            if !(no_workspace && failure.ends_with("hangs from nothing")) {
                return Err(failure);
            }
            *ledger
                .entry("a node left with no Workspace when rc.14 lost the Workspace")
                .or_default() += 1;
        }
        for (id, held) in &state {
            if let Some(life) = self.lives.get(id)
                && life.open.is_some()
                && !life.names.contains(&held.name)
            {
                return Err(format!(
                    "{id} is named {:?}, a name no device gave it",
                    held.name
                ));
            }
        }
        Ok(ledger)
    }
}

/// Fails on a node whose parent is missing, or whose ancestry never reaches
/// [`WORKSPACE`], or on two nodes with the address one open gave one.
fn check_tree(state: &BTreeMap<Uuid, Held>) -> Result<(), String> {
    let mut urls = BTreeSet::new();
    for (id, held) in state {
        if let Some(url) = &held.url
            && !urls.insert(url.clone())
        {
            return Err(format!("two nodes hold {url}"));
        }
        if *id == WORKSPACE {
            continue;
        }
        let mut at = *id;
        let mut steps = 0;
        while at != WORKSPACE {
            let Some(parent) = state.get(&at).and_then(|held| held.parent) else {
                return Err(format!("{id} hangs from nothing"));
            };
            at = parent;
            steps += 1;
            if steps > state.len() {
                return Err(format!("{id} is in a cycle"));
            }
        }
    }
    Ok(())
}

fn describe_difference(all: &[BTreeMap<Uuid, Held>]) -> String {
    let mut out = String::new();
    for (at, held) in all.iter().enumerate() {
        out.push_str(&format!(
            "\ndevice {}: {:?}",
            at + 1,
            held.keys().collect::<Vec<_>>()
        ));
    }
    out
}
