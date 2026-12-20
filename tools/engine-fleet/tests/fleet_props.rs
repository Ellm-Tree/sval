// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! Random fleets: two to four devices, some on the shipped release and some
//! born in Loro, opening, closing, renaming, moving and pinning, syncing,
//! updating and waiting in any order. Each case holds at most one uncommon
//! event beside those: a device's clock off by more than a few minutes,
//! from the start or from a jump, a peer's file hidden from the listing or
//! unreadable, a reinstall, or a crash. Once every device has updated and
//! synced, [`fleet::sim::Fleet::finish`] judges the state: every device
//! holds the same; no node twice; nothing lost in Loro back; nothing no
//! device closed gone; no cycle and no orphan.
//!
//! `FLEET_CASES` sets how many cases run and `FLEET_SEED` which ones. The
//! seed is fixed so that CI judges the same cases on every run, and a case
//! it fails fails again on the next; another seed explores further.

use std::sync::Mutex;

use fleet::WORKSPACE;
use fleet::sim::{Clock, DAY, Fleet, Ledger, SECOND, YEAR};
use proptest::prelude::*;
use proptest::test_runner::{Config, FileFailurePersistence, RngSeed, TestCaseError, TestRunner};

/// How many cases run when `FLEET_CASES` is unset.
const CASES: u32 = 2_000;

/// Which cases run when `FLEET_SEED` is unset.
const SEED: u64 = 1;

#[derive(Debug, Clone, Copy)]
enum Start {
    /// On the shipped release, holding the workspace.
    Old,
    /// On this build with no data.
    BornInLoro,
}

#[derive(Debug, Clone)]
enum Op {
    OpenTab {
        at: usize,
        parent: usize,
    },
    OpenGroup {
        at: usize,
    },
    Close {
        at: usize,
        pick: usize,
    },
    Rename {
        at: usize,
        pick: usize,
    },
    Move {
        at: usize,
        pick: usize,
        parent: usize,
    },
    Pin {
        at: usize,
        pick: usize,
    },
    Round {
        at: usize,
    },
    Profile {
        at: usize,
    },
    Shared {
        at: usize,
    },
    Update {
        at: usize,
    },
    Crash {
        at: usize,
    },
    Jump {
        at: usize,
        clock: Clock,
    },
    Wait {
        ms: u64,
    },
    /// A cloud client's listing leaves out a device's file for a while.
    Hide {
        at: usize,
        json: bool,
    },
    /// A cloud client lists a device's `.loro` file but cannot read it yet,
    /// as a file not yet downloaded.
    Evict {
        at: usize,
    },
    Reveal,
    /// The app is deleted and installed again on the shipped release,
    /// keeping its device id, and syncs as it starts.
    Reinstall {
        at: usize,
    },
}

const MINUTE: i64 = 60 * SECOND;

/// 2100-01-01.
const YEAR_2100: u64 = 4_102_444_800_000;

/// A clock within a few seconds of the true time.
fn ordinary_clock() -> impl Strategy<Value = Clock> {
    prop::sample::select(vec![0, SECOND, -SECOND]).prop_map(Clock::Off)
}

/// A clock off by more than a few minutes, or stopped.
fn uncommon_clock() -> impl Strategy<Value = Clock> {
    let listed = [
        4 * DAY,
        -4 * DAY,
        3 * YEAR,
        -3 * YEAR,
        40 * YEAR,
        -40 * YEAR,
    ];
    prop_oneof![
        4 => prop::sample::select(listed.to_vec()).prop_map(Clock::Off),
        1 => Just(Clock::Fixed(0)),
        1 => (YEAR_2100..YEAR_2100 * 2).prop_map(Clock::Fixed),
        2 => (10 * MINUTE..=40 * YEAR).prop_map(Clock::Off),
        2 => (-40 * YEAR..=-10 * MINUTE).prop_map(Clock::Off),
    ]
}

/// What a user does and what syncing does, in any order.
fn ordinary_op() -> impl Strategy<Value = Op> {
    let at = 0..4usize;
    let pick = 0..64usize;
    prop_oneof![
        5 => (at.clone(), pick.clone()).prop_map(|(at, parent)| Op::OpenTab { at, parent }),
        1 => at.clone().prop_map(|at| Op::OpenGroup { at }),
        4 => (at.clone(), pick.clone()).prop_map(|(at, pick)| Op::Close { at, pick }),
        2 => (at.clone(), pick.clone()).prop_map(|(at, pick)| Op::Rename { at, pick }),
        2 => (at.clone(), pick.clone(), pick.clone())
            .prop_map(|(at, pick, parent)| Op::Move { at, pick, parent }),
        1 => (at.clone(), pick.clone()).prop_map(|(at, pick)| Op::Pin { at, pick }),
        6 => at.clone().prop_map(|at| Op::Round { at }),
        1 => at.clone().prop_map(|at| Op::Profile { at }),
        1 => at.clone().prop_map(|at| Op::Shared { at }),
        2 => at.clone().prop_map(|at| Op::Update { at }),
        1 => (at, ordinary_clock()).prop_map(|(at, clock)| Op::Jump { at, clock }),
        1 => prop_oneof![Just(1_000u64), Just(DAY as u64), Just(40 * DAY as u64)]
            .prop_map(|ms| Op::Wait { ms }),
        1 => Just(Op::Reveal),
    ]
}

/// One uncommon event.
#[derive(Debug, Clone)]
enum Uncommon {
    /// A device starts on this clock.
    Clock { at: usize, clock: Clock },
    /// This op runs before the op at `index`, or after the last.
    Op { index: usize, op: Op },
}

fn uncommon() -> impl Strategy<Value = Uncommon> {
    let at = 0..4usize;
    let op = prop_oneof![
        (at.clone(), uncommon_clock()).prop_map(|(at, clock)| Op::Jump { at, clock }),
        (at.clone(), any::<bool>()).prop_map(|(at, json)| Op::Hide { at, json }),
        at.clone().prop_map(|at| Op::Evict { at }),
        at.clone().prop_map(|at| Op::Reinstall { at }),
        at.clone().prop_map(|at| Op::Crash { at }),
    ];
    prop_oneof![
        (at, uncommon_clock()).prop_map(|(at, clock)| Uncommon::Clock { at, clock }),
        (0..60usize, op).prop_map(|(index, op)| Uncommon::Op { index, op }),
    ]
}

#[derive(Debug, Clone)]
struct Case {
    devices: Vec<(Start, Clock)>,
    timer_now: bool,
    ops: Vec<Op>,
}

fn case() -> impl Strategy<Value = Case> {
    let start = prop_oneof![4 => Just(Start::Old), 1 => Just(Start::BornInLoro)];
    (
        prop::collection::vec((start, ordinary_clock()), 2..=4),
        any::<bool>(),
        prop::collection::vec(ordinary_op(), 0..60),
        prop::option::of(uncommon()),
    )
        .prop_map(|(mut devices, timer_now, mut ops, uncommon)| {
            // Only a device on the shipped release starts with the
            // workspace the others take from the folder.
            devices[0].0 = Start::Old;
            match uncommon {
                Some(Uncommon::Clock { at, clock }) => {
                    let count = devices.len();
                    devices[at % count].1 = clock;
                }
                Some(Uncommon::Op { index, op }) => ops.insert(index.min(ops.len()), op),
                None => {}
            }
            Case {
                devices,
                timer_now,
                ops,
            }
        })
}

/// Device `at`'s nodes other than the workspace, in order, and the nodes a
/// node can go under there.
fn choices(fleet: &Fleet, at: usize) -> (Vec<fleet::Uuid>, Vec<fleet::Uuid>) {
    let held = fleet.held(at);
    let nodes = held.keys().copied().filter(|id| *id != WORKSPACE).collect();
    let parents = held
        .iter()
        .filter(|(_, held)| !held.tab)
        .map(|(id, _)| *id)
        .collect();
    (nodes, parents)
}

fn nth<T: Copy>(items: &[T], pick: usize) -> Option<T> {
    (!items.is_empty()).then(|| items[pick % items.len()])
}

fn run(case: &Case) -> Result<Ledger, String> {
    let mut fleet = Fleet::new();
    for (start, clock) in &case.devices {
        match start {
            Start::Old => fleet.add_old(*clock),
            Start::BornInLoro => fleet.add_born_in_loro(*clock),
        };
    }
    if case.timer_now {
        fleet.give_timer_now();
    }
    let count = fleet.len();
    for op in &case.ops {
        match *op {
            Op::OpenTab { at, parent } => {
                let (_, parents) = choices(&fleet, at % count);
                if let Some(parent) = nth(&parents, parent) {
                    fleet.open_tab(at % count, parent);
                }
            }
            Op::OpenGroup { at } => {
                fleet.open_group(at % count);
            }
            Op::Close { at, pick } => {
                let (nodes, _) = choices(&fleet, at % count);
                if let Some(node) = nth(&nodes, pick) {
                    fleet.close(at % count, node);
                }
            }
            Op::Rename { at, pick } => {
                let (nodes, _) = choices(&fleet, at % count);
                if let Some(node) = nth(&nodes, pick) {
                    fleet.rename(at % count, node, &format!("Name {pick}"));
                }
            }
            Op::Move { at, pick, parent } => {
                let (nodes, parents) = choices(&fleet, at % count);
                if let (Some(node), Some(parent)) = (nth(&nodes, pick), nth(&parents, parent)) {
                    fleet.move_to(at % count, node, parent);
                }
            }
            Op::Pin { at, pick } => {
                let (nodes, _) = choices(&fleet, at % count);
                if let Some(node) = nth(&nodes, pick) {
                    fleet.pin(at % count, node);
                }
            }
            Op::Round { at } => fleet.round(at % count),
            Op::Profile { at } => fleet.sync_profile(at % count),
            Op::Shared { at } => fleet.sync_shared(at % count),
            Op::Update { at } => {
                fleet.update(at % count);
            }
            Op::Crash { at } => fleet.crash(at % count),
            Op::Jump { at, clock } => fleet.set_clock(at % count, clock),
            Op::Wait { ms } => fleet.wait(ms),
            Op::Hide { at, json } => {
                let number = (at % count) as u8 + 1;
                if json {
                    fleet.folder().shared().hide_json_of(number);
                } else {
                    fleet.folder().shared().hide_loro_of(number);
                }
            }
            Op::Evict { at } => {
                let number = (at % count) as u8 + 1;
                if fleet.folder().shared().has_loro_of(number) {
                    fleet.folder().shared().break_loro_of(number);
                }
            }
            Op::Reveal => fleet.folder().shared().reveal(),
            Op::Reinstall { at } => {
                if fleet.reinstall(at % count) {
                    fleet.round(at % count);
                }
            }
        }
    }
    fleet.finish()
}

#[test]
fn mixed_version_fleets_settle_under_any_clock() {
    let cases = std::env::var("FLEET_CASES")
        .ok()
        .and_then(|cases| cases.parse().ok())
        .unwrap_or(CASES);
    let seed = std::env::var("FLEET_SEED")
        .ok()
        .and_then(|seed| seed.parse().ok())
        .unwrap_or(SEED);
    let config = Config {
        cases,
        rng_seed: RngSeed::Fixed(seed),
        failure_persistence: Some(Box::new(FileFailurePersistence::Direct(
            "proptest-regressions/fleet_props.txt",
        ))),
        ..Config::default()
    };
    let ledger = Mutex::new(Ledger::new());
    let mut runner = TestRunner::new(config);
    let started = std::time::Instant::now();
    let result = runner.run(&case(), |case| {
        let found = run(&case).map_err(TestCaseError::fail)?;
        let mut total = ledger.lock().expect("no case panics holding the ledger");
        for (kind, count) in found {
            *total.entry(kind).or_default() += count;
        }
        Ok(())
    });
    eprintln!(
        "{cases} cases in {:.1} s; left to the shipped release: {:#?}",
        started.elapsed().as_secs_f64(),
        ledger.lock().expect("no case panicked")
    );
    if let Err(failure) = result {
        panic!("{failure}");
    }
}
