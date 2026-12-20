// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! The owner's conditions for moving a user's devices to Loro, each as a
//! fleet of devices on the shipped release that update one by one while the
//! others stay in use:
//!
//! 1. A user has one to four devices syncing, an iPhone among them.
//! 2. Any one of them may update first.
//! 3. Updates may come days, weeks or months apart.
//! 4. Updates come at any time, in any order, some at once.
//! 5. A device stays in use before and after it updates, while others have
//!    not.
//!
//! And any clock may be off by any amount. Each test ends with every device
//! moved and the state judged by [`Fleet::finish`].

use std::collections::BTreeSet;

use fleet::sim::{Clock, DAY, Fleet, Ledger, SECOND, YEAR};
use fleet::{Device, Uuid, WORKSPACE};

/// The clock each of the four devices runs on in a test that skews them:
/// one fast by days, one slow by years, one a second off, one right.
const SKEWED: [Clock; 4] = [
    Clock::Off(4 * DAY),
    Clock::Off(-3 * YEAR),
    Clock::Off(SECOND),
    Clock::Off(0),
];

const RIGHT: [Clock; 4] = [Clock::Off(0); 4];

/// Four devices on the shipped release, each with two tabs of its own that
/// every device holds.
fn four_old(clocks: [Clock; 4]) -> Fleet {
    let mut fleet = Fleet::new();
    for clock in clocks {
        fleet.add_old(clock);
    }
    // The later devices take the workspace from the first.
    rounds(&mut fleet, 2);
    for at in 0..4 {
        fleet
            .open_tab(at, WORKSPACE)
            .expect("the workspace is there");
        fleet
            .open_tab(at, WORKSPACE)
            .expect("the workspace is there");
    }
    rounds(&mut fleet, 2);
    fleet
}

/// `count` whole passes on every device, in order.
fn rounds(fleet: &mut Fleet, count: usize) {
    for _ in 0..count {
        for at in 0..fleet.len() {
            fleet.round(at);
        }
    }
}

/// The tabs device `at` holds, oldest first.
fn tabs(fleet: &Fleet, at: usize) -> Vec<Uuid> {
    fleet
        .held(at)
        .into_iter()
        .filter(|(_, held)| held.tab)
        .map(|(id, _)| id)
        .collect()
}

/// What a person does on device `at` in one sitting: opens two tabs, one in
/// a new group, renames the oldest tab, moves the next into the group, and
/// closes the third. Returns the tab it closed.
fn use_device(fleet: &mut Fleet, at: usize, step: usize) -> Option<Uuid> {
    fleet.open_tab(at, WORKSPACE);
    let group = fleet.open_group(at);
    if let Some(group) = group {
        fleet.open_tab(at, group);
    }
    let held = tabs(fleet, at);
    if let Some(first) = held.first() {
        fleet.rename(at, *first, &format!("Renamed on {} at {step}", at + 1));
    }
    if let (Some(second), Some(group)) = (held.get(1), group) {
        fleet.move_to(at, *second, group);
    }
    let closed = held.get(2).copied();
    if let Some(third) = closed {
        fleet.close(at, third);
    }
    closed
}

/// Every device in `order` updates in turn. Before each update, every
/// device is used and synced; after it, the updated device and every other
/// keeps being used. Returns the tabs devices closed once in Loro.
fn update_in_order(
    fleet: &mut Fleet,
    order: &[usize],
    between: impl Fn(&mut Fleet),
) -> BTreeSet<Uuid> {
    let mut closed_in_loro = BTreeSet::new();
    for (step, at) in order.iter().enumerate() {
        for user in 0..fleet.len() {
            let on_loro = fleet.device(user).on_loro();
            if let Some(closed) = use_device(fleet, user, step)
                && on_loro
            {
                closed_in_loro.insert(closed);
            }
        }
        rounds(fleet, 1);
        between(fleet);
        fleet.update(*at);
        rounds(fleet, 3);
        assert_held_closed(fleet, &closed_in_loro);
    }
    closed_in_loro
}

/// No device in Loro holds a tab a device closed in Loro.
fn assert_held_closed(fleet: &Fleet, closed: &BTreeSet<Uuid>) {
    for at in 0..fleet.len() {
        if fleet.device(at).on_loro() {
            let back: Vec<_> = tabs(fleet, at)
                .into_iter()
                .filter(|id| closed.contains(id))
                .collect();
            assert!(back.is_empty(), "device {} holds {back:?}", at + 1);
        }
    }
}

/// Moves the rest, judges the state, and checks the tabs closed in Loro
/// stayed closed.
fn finish(fleet: &mut Fleet, closed_in_loro: &BTreeSet<Uuid>) -> Ledger {
    let ledger = fleet.finish().unwrap_or_else(|failure| panic!("{failure}"));
    assert_held_closed(fleet, closed_in_loro);
    ledger
}

#[test]
fn any_one_device_may_update_first() {
    for first in 0..4 {
        let mut fleet = four_old(SKEWED);
        let order: Vec<usize> = std::iter::once(first)
            .chain((0..4).filter(|at| *at != first))
            .collect();
        let closed = update_in_order(&mut fleet, &order, |_| {});
        assert!(!closed.is_empty(), "a device in Loro closed a tab");
        finish(&mut fleet, &closed);
    }
}

#[test]
fn updates_may_come_weeks_apart() {
    let mut fleet = four_old(SKEWED);
    fleet.give_timer_now();
    let closed = update_in_order(&mut fleet, &[2, 0, 3, 1], |fleet| {
        fleet.wait(5 * 7 * DAY as u64);
    });
    finish(&mut fleet, &closed);
}

#[test]
fn a_device_idle_for_months_updates_last() {
    let mut fleet = four_old(SKEWED);
    fleet.give_timer_now();
    // Device 4 is put away; the others update and keep going for months.
    let mut closed = BTreeSet::new();
    for (step, at) in [0, 1, 2].into_iter().enumerate() {
        for user in 0..3 {
            let on_loro = fleet.device(user).on_loro();
            if let Some(tab) = use_device(&mut fleet, user, step)
                && on_loro
            {
                closed.insert(tab);
            }
            fleet.round(user);
        }
        fleet.update(at);
        for _ in 0..3 {
            for user in 0..3 {
                fleet.round(user);
            }
        }
        fleet.wait(40 * DAY as u64);
    }
    for _ in 0..3 {
        for user in 0..3 {
            fleet.round(user);
        }
        fleet.wait(40 * DAY as u64);
    }
    // Device 4 wakes on the shipped release, is used, and updates.
    use_device(&mut fleet, 3, 9);
    fleet.round(3);
    fleet.update(3);
    rounds(&mut fleet, 3);
    assert_held_closed(&fleet, &closed);
    finish(&mut fleet, &closed);
}

#[test]
fn two_devices_update_at_once() {
    let mut fleet = four_old(SKEWED);
    use_device(&mut fleet, 0, 0);
    use_device(&mut fleet, 3, 0);
    // Devices 1 and 4 update together and take their passes in turn, each
    // pass of one between the same passes of the other.
    fleet.update(0);
    fleet.update(3);
    for _ in 0..4 {
        for at in [0, 3] {
            fleet.sync_profile(at);
        }
        for at in [3, 0] {
            fleet.sync_shared(at);
        }
        for at in [0, 3] {
            fleet.sync_profile(at);
        }
    }
    let mut closed = BTreeSet::new();
    closed.extend(use_device(&mut fleet, 0, 1));
    closed.extend(use_device(&mut fleet, 3, 1));
    use_device(&mut fleet, 1, 1);
    rounds(&mut fleet, 2);
    assert_held_closed(&fleet, &closed);
    // Then devices 2 and 3 update at once, neither seeing the other's
    // file in Loro until both have moved.
    fleet.update(1);
    fleet.update(2);
    fleet.folder().shared().hide_loro_of(2);
    fleet.folder().shared().hide_loro_of(3);
    for _ in 0..4 {
        fleet.round(1);
        fleet.round(2);
    }
    fleet.folder().shared().reveal();
    rounds(&mut fleet, 2);
    finish(&mut fleet, &closed);
}

#[test]
fn old_devices_keep_working_throughout() {
    // Right clocks: under skewed ones the shipped release brings closed
    // tabs back among the old devices, which the device in Loro, having
    // taken the close, rightly leaves closed.
    let mut fleet = four_old(RIGHT);
    fleet.update(1);
    rounds(&mut fleet, 3);
    // Devices 1, 3 and 4 stay on the shipped release and keep opening,
    // editing, moving and closing; device 2, in Loro, takes in each change.
    for step in 0..4 {
        for at in [0, 2, 3] {
            use_device(&mut fleet, at, step);
            fleet.round(at);
        }
        rounds(&mut fleet, 2);
        let old = tabs(&fleet, 0);
        for at in [2, 3] {
            assert_eq!(tabs(&fleet, at), old, "the old devices agree");
        }
        assert_eq!(tabs(&fleet, 1), old, "the device in Loro has every change");
    }
    finish(&mut fleet, &BTreeSet::new());
}

#[test]
fn a_device_updates_while_another_is_in_use() {
    let mut fleet = four_old(RIGHT);
    fleet.update(0);
    // Device 2, on the shipped release, is used between every pass of
    // device 1's move, and each of its changes must reach device 1.
    for step in 0..6 {
        use_device(&mut fleet, 1, step);
        fleet.round(1);
        fleet.sync_profile(0);
        use_device(&mut fleet, 1, step);
        fleet.round(1);
        fleet.sync_shared(0);
        fleet.sync_profile(0);
    }
    fleet.round(1);
    fleet.round(0);
    assert_eq!(tabs(&fleet, 0), tabs(&fleet, 1));
    assert_eq!(fleet.held(0), fleet.held(1));
    finish(&mut fleet, &BTreeSet::new());
}

/// Every order of a permutation of `items`, by Heap's algorithm.
fn orders(items: &mut [usize], k: usize, out: &mut Vec<Vec<usize>>) {
    if k <= 1 {
        out.push(items.to_vec());
        return;
    }
    orders(items, k - 1, out);
    for i in 0..k - 1 {
        if k.is_multiple_of(2) {
            items.swap(i, k - 1);
        } else {
            items.swap(0, k - 1);
        }
        orders(items, k - 1, out);
    }
}

#[test]
fn updates_in_every_order() {
    let mut all = Vec::new();
    orders(&mut [0, 1, 2, 3], 4, &mut all);
    assert_eq!(all.len(), 24);
    assert_eq!(all.iter().collect::<BTreeSet<_>>().len(), 24);
    for order in all {
        let mut fleet = four_old(SKEWED);
        let closed = update_in_order(&mut fleet, &order, |_| {});
        finish(&mut fleet, &closed);
    }
}

/// 2026-12-16, when the friend's Mac stamped its files 2026-12-20.
const DECEMBER_16: u64 = 1_797_379_200_000;

/// The friend's folder: three Macs and Linux machines and an iPhone on
/// Dropbox, one Mac running four days fast. On the shipped
/// release a tab the fast Mac last touched comes back after another device
/// closes it. Once devices have moved to Loro, in any order, no close made
/// in Loro returns.
#[test]
fn a_mac_four_days_fast_cannot_bring_back_closed_tabs() {
    let mut all = Vec::new();
    orders(&mut [0, 1, 2, 3], 4, &mut all);
    let mut resurrected_before = 0;
    for order in all {
        let mut fleet = Fleet::starting_at(DECEMBER_16);
        let fast = fleet.add_old(Clock::Off(4 * DAY));
        for _ in 0..3 {
            fleet.add_old(Clock::Off(0));
        }
        // The fast Mac opens tabs and touches every tab it holds.
        for _ in 0..12 {
            fleet.open_tab(fast, WORKSPACE);
        }
        rounds(&mut fleet, 2);
        for (n, tab) in tabs(&fleet, fast).into_iter().enumerate() {
            fleet.rename(fast, tab, &format!("Touched on the fast Mac {n}"));
        }
        rounds(&mut fleet, 2);

        // On the shipped release, a close on another device comes back.
        let victim = tabs(&fleet, 1)[0];
        fleet.close(1, victim);
        rounds(&mut fleet, 2);
        if tabs(&fleet, 1).contains(&victim) {
            resurrected_before += 1;
        }

        let mut closed_in_loro = BTreeSet::new();
        for at in order {
            fleet.update(at);
            rounds(&mut fleet, 3);
            // Each device in Loro closes a tab the fast Mac touched, and
            // the fast Mac, still on the shipped release or not, touches
            // every tab again.
            for user in 0..4 {
                if !fleet.device(user).on_loro() {
                    continue;
                }
                let target = tabs(&fleet, user)
                    .into_iter()
                    .find(|tab| !closed_in_loro.contains(tab));
                if let Some(tab) = target {
                    fleet.close(user, tab);
                    closed_in_loro.insert(tab);
                }
            }
            for tab in tabs(&fleet, fast) {
                fleet.rename(fast, tab, "Touched again on the fast Mac");
            }
            // Two whole rounds carry each close to every device.
            for _ in 0..2 {
                rounds(&mut fleet, 2);
                assert_held_closed(&fleet, &closed_in_loro);
            }
        }
        assert!(!closed_in_loro.is_empty());
        finish(&mut fleet, &closed_in_loro);
        for at in 0..4 {
            assert!(matches!(fleet.device(at), Device::New(_)));
        }
    }
    assert_eq!(
        resurrected_before, 24,
        "the shipped release brings the closed tab back"
    );
}

/// Device 1's clock runs three years ahead while it opens a tab, and is put
/// right before it updates. Its `.json` file then carries the fast
/// watermark, and the tab it opens after the update is newer than the file.
/// Every other device updating afterwards reads that file, and none of
/// them closes the new tab.
#[test]
fn a_tab_opened_after_a_fast_clock_is_put_right_survives_the_others_moving() {
    let mut fleet = Fleet::new();
    for _ in 0..3 {
        fleet.add_old(Clock::Off(0));
    }
    fleet.set_clock(0, Clock::Off(94_608_000_000));
    fleet
        .open_tab(0, WORKSPACE)
        .expect("the workspace is there");
    fleet.set_clock(0, Clock::Off(0));
    fleet.round(0);
    fleet.update(0);
    let tab = fleet
        .open_tab(0, WORKSPACE)
        .expect("the workspace is there");
    fleet.finish().unwrap_or_else(|failure| panic!("{failure}"));
    for at in 0..3 {
        assert!(fleet.held(at).contains_key(&tab));
    }
}

/// The excuse for a reinstalled copy's lost take-back covers only a close
/// made on the shipped release. Device 1 opens a tab, is installed again,
/// updates and closes the tab in Loro. A tab brought back after that is
/// caught.
#[test]
fn a_tab_closed_in_loro_that_comes_back_is_caught_beside_a_reinstall() {
    let mut fleet = Fleet::new();
    fleet.add_old(Clock::Off(0));
    fleet.add_born_in_loro(Clock::Off(0));
    fleet.add_old(Clock::Off(0));
    let tab = fleet
        .open_tab(0, WORKSPACE)
        .expect("the workspace is there");
    fleet.round(0);
    fleet.round(1);
    fleet.reinstall(0);
    fleet.round(0);
    fleet.update(0);
    rounds(&mut fleet, 2);
    assert!(fleet.close(0, tab), "device 1 holds the tab");
    rounds(&mut fleet, 2);
    fleet.bring_back_unrecorded(1, tab, WORKSPACE);
    let failure = fleet.finish().expect_err("a Loro close came back");
    assert!(failure.contains("closed it in Loro"), "{failure}");
}

/// A close made on the shipped release by a device never installed again
/// that comes back is caught too.
#[test]
fn a_tab_closed_on_the_shipped_release_that_comes_back_is_caught() {
    let mut fleet = Fleet::new();
    fleet.add_old(Clock::Off(0));
    fleet.add_old(Clock::Off(0));
    fleet.add_born_in_loro(Clock::Off(0));
    let tab = fleet
        .open_tab(0, WORKSPACE)
        .expect("the workspace is there");
    rounds(&mut fleet, 2);
    assert!(fleet.close(1, tab), "device 2 holds the tab");
    rounds(&mut fleet, 2);
    fleet.bring_back_unrecorded(2, tab, WORKSPACE);
    let failure = fleet.finish().expect_err("an old-format close came back");
    assert!(
        failure.contains("closed it on the shipped release"),
        "{failure}"
    );
}

/// Device 1 updates and closes a tab before its move commits, backs up its
/// file in the folder, and starts again before the reconcile. Device 2's
/// `.loro` file can't be read then, so device 1's move waits and its
/// passes over the folder run the old format's: the tab its own `.json`
/// file still holds stays closed.
#[test]
fn a_close_made_as_a_device_moves_holds_when_it_starts_again_waiting() {
    let mut fleet = Fleet::new();
    for _ in 0..3 {
        fleet.add_old(Clock::Off(0));
    }
    let tab = fleet
        .open_tab(0, WORKSPACE)
        .expect("the workspace is there");
    fleet.update(1);
    fleet.round(0);
    fleet.round(1);
    fleet.update(2);
    fleet.update(0);
    assert!(fleet.close(0, tab), "device 1 holds the tab");
    fleet.round(0);
    fleet.crash(0);
    fleet.folder().shared().break_loro_of(2);
    fleet.round(0);
    assert!(!fleet.held(0).contains_key(&tab), "the close holds");
    fleet.finish().unwrap_or_else(|failure| panic!("{failure}"));
}

/// Device 1 moves alone and trims its file to its head. Device 3 moves
/// while device 1's `.loro` file is left out of the listing, and publishes
/// a history beside that trim. Both start again before their reconcile is
/// kept, so no order imports both files. Each imports on its own, so
/// neither holds the other's move back, and device 2 updates too.
#[test]
fn moves_go_on_past_files_trimmed_apart_while_one_was_hidden() {
    let mut fleet = Fleet::new();
    for _ in 0..3 {
        fleet.add_old(Clock::Off(0));
    }
    fleet.round(0);
    fleet.update(2);
    fleet.update(0);
    fleet.sync_profile(2);
    fleet.folder().shared().hide_loro_of(1);
    fleet.round(0);
    fleet.sync_shared(0);
    fleet.crash(0);
    fleet.sync_shared(2);
    fleet.crash(2);
    fleet.finish().unwrap_or_else(|failure| panic!("{failure}"));
}

/// The shipped release takes a tab a waiting move made in Loro from that
/// device's file, keeps it, and edits it.
#[test]
fn the_shipped_release_keeps_a_tab_a_waiting_move_made() {
    let mut fleet = Fleet::new();
    fleet.add_old(Clock::Off(0));
    fleet.add_old(Clock::Off(0));
    fleet.add_born_in_loro(Clock::Off(0));
    rounds(&mut fleet, 1);
    fleet.folder().shared().break_loro_of(3);
    fleet.update(0);
    for _ in 0..2 {
        fleet.round(0);
        fleet.round(1);
    }
    assert!(fleet.device(0).waits_to_meet_folder());
    let tab = fleet
        .open_tab(0, WORKSPACE)
        .expect("the workspace is there");
    for _ in 0..2 {
        fleet.round(0);
        fleet.round(1);
    }
    assert!(
        fleet.held(1).contains_key(&tab),
        "taken in on the shipped release"
    );
    assert!(fleet.rename(1, tab, "Renamed"));
    for _ in 0..2 {
        fleet.round(0);
        fleet.round(1);
    }
    assert!(fleet.held(1).contains_key(&tab));
    assert!(fleet.device(0).waits_to_meet_folder());
    fleet.finish().unwrap_or_else(|failure| panic!("{failure}"));
    for at in 0..3 {
        assert!(fleet.held(at).contains_key(&tab), "device {}", at + 1);
    }
}

/// Device 1, in Loro, closes a tab and shares the close with a pass over
/// the folder alone, and device 2 takes it. Device 1 then stops without
/// keeping its profile. The close was out of its hands once shared, so a
/// tab brought back after that is caught.
#[test]
fn a_loro_close_shared_before_a_crash_that_comes_back_is_caught() {
    let mut fleet = Fleet::new();
    fleet.add_old(Clock::Off(0));
    fleet.add_old(Clock::Off(0));
    rounds(&mut fleet, 2);
    fleet.update(0);
    fleet.update(1);
    rounds(&mut fleet, 3);
    let tab = fleet
        .open_tab(0, WORKSPACE)
        .expect("the workspace is there");
    rounds(&mut fleet, 2);
    assert!(fleet.held(1).contains_key(&tab), "device 2 took the tab");
    assert!(fleet.close(0, tab));
    fleet.sync_shared(0);
    fleet.round(1);
    assert!(!fleet.held(1).contains_key(&tab), "device 2 took the close");
    fleet.crash(0);
    rounds(&mut fleet, 2);
    fleet.bring_back_unrecorded(1, tab, WORKSPACE);
    let failure = fleet.finish().expect_err("a Loro close came back");
    assert!(failure.contains("closed it in Loro"), "{failure}");
}

/// A device whose move waits opens a tab, and a device on the shipped
/// release takes it and closes it. The close holds on every device, the
/// closer's included once it updates.
#[test]
fn the_shipped_release_closes_a_tab_made_in_loro_while_a_move_waits() {
    let mut fleet = Fleet::new();
    fleet.add_old(Clock::Off(0));
    fleet.add_old(Clock::Off(0));
    fleet.add_born_in_loro(Clock::Off(0));
    rounds(&mut fleet, 1);
    fleet.folder().shared().break_loro_of(3);
    fleet.update(0);
    for _ in 0..2 {
        fleet.round(0);
        fleet.round(1);
    }
    assert!(fleet.device(0).waits_to_meet_folder());
    let tab = fleet
        .open_tab(0, WORKSPACE)
        .expect("the workspace is there");
    for _ in 0..2 {
        fleet.round(0);
        fleet.round(1);
    }
    assert!(
        fleet.held(1).contains_key(&tab),
        "taken in on the shipped release"
    );
    assert!(fleet.close(1, tab));
    for _ in 0..2 {
        fleet.round(0);
        fleet.round(1);
    }
    assert!(
        !fleet.held(0).contains_key(&tab),
        "the waiting device closes it"
    );
    fleet.finish().unwrap_or_else(|failure| panic!("{failure}"));
    for at in 0..3 {
        assert!(!fleet.held(at).contains_key(&tab), "device {}", at + 1);
    }
}

/// Device 1 opens tabs and is installed again on the shipped release, so
/// the shipped release left to itself loses the first tab when device 2
/// updates. Loro keeps it, device 2 renames it in Loro, and a defect then
/// loses it with no close. The shipped release's loss came before that
/// rename, so it excuses nothing, and the loss is caught.
#[test]
fn a_loss_in_loro_after_the_shipped_release_alone_lost_the_node_is_caught() {
    let mut fleet = Fleet::new();
    for _ in 0..4 {
        fleet.add_old(Clock::Off(0));
    }
    let tab = fleet
        .open_tab(0, WORKSPACE)
        .expect("the workspace is there");
    fleet.open_tab(0, WORKSPACE);
    fleet.open_tab(0, WORKSPACE);
    fleet.round(0);
    fleet.reinstall(0);
    fleet.update(1);
    fleet.round(1);
    fleet.open_tab(0, WORKSPACE);
    fleet.sync_shared(0);
    assert!(fleet.rename(1, tab, "Renamed"), "Loro keeps the tab");
    rounds(&mut fleet, 2);
    fleet.drop_unrecorded(1, tab);
    rounds(&mut fleet, 2);
    let failure = fleet.finish().expect_err("a loss in Loro is caught");
    assert!(failure.contains("never closed and is gone"), "{failure}");
}

/// Device 2, born in Loro, publishes its file and loses sight of it. Device
/// 1 updates and moves without it, then starts again from a file trimmed
/// past it. Device 2 starts again and meets device 1's file while its own
/// still fails to read. A tab it then opens and pins reaches device 1.
#[test]
fn a_device_that_cannot_read_its_own_file_still_shares_what_it_does_next() {
    let mut fleet = Fleet::new();
    fleet.add_old(Clock::Off(0));
    fleet.add_born_in_loro(Clock::Off(0));
    rounds(&mut fleet, 1);
    fleet.folder().shared().hide_loro_of(2);
    fleet.folder().shared().break_loro_of(2);
    fleet.update(0);
    fleet
        .open_tab(0, WORKSPACE)
        .expect("the workspace is there");
    fleet.round(0);
    fleet.round(0);
    fleet.crash(1);
    fleet.round(1);
    fleet.crash(0);
    let tab = fleet
        .open_tab(1, WORKSPACE)
        .expect("the workspace is there");
    assert!(fleet.pin(1, tab));
    fleet.finish().unwrap_or_else(|failure| panic!("{failure}"));
    let held = fleet.held(0);
    assert!(held.get(&tab).is_some_and(|tab| tab.pinned), "{held:?}");
}

/// Device 1 moves a tab on the shipped release and updates before its next
/// pass over the folder, so its `.json` file there never holds the move.
/// Device 2 updates, and its pass over the folder runs the old format's
/// until its move commits: it reads device 1's `.json` file and none of
/// the `.loro` files. It closes the tab beside a move it never saw, which
/// the shipped release among its own devices undoes as well, so the tab
/// coming back is the shipped release's doing.
#[test]
fn a_close_before_a_move_commits_beside_an_edit_only_loro_held_is_the_shipped_releases() {
    let mut fleet = Fleet::new();
    fleet.add_old(Clock::Off(0));
    fleet.add_old(Clock::Off(0));
    let tab = fleet
        .open_tab(0, WORKSPACE)
        .expect("the workspace is there");
    rounds(&mut fleet, 1);
    fleet.open_tab(0, WORKSPACE);
    assert!(fleet.move_to(0, tab, WORKSPACE));
    fleet.update(0);
    fleet.round(0);
    fleet.update(1);
    fleet.round(0);
    assert!(fleet.folder().shared().has_loro_of(1), "device 1 moved");
    fleet.sync_shared(1);
    assert!(
        !fleet.device(1).on_loro(),
        "device 2's move waits to commit"
    );
    assert!(fleet.close(1, tab), "device 2 holds the tab");
    let ledger = fleet.finish().unwrap_or_else(|failure| panic!("{failure}"));
    assert_eq!(
        ledger.get("rc.14 close beside an edit it never saw"),
        Some(&1),
        "{ledger:?}"
    );
}

/// As above, but device 1 shares its move on the shipped release before
/// it updates, so device 2's close covers every write and holds.
#[test]
fn a_close_before_a_move_commits_beside_an_edit_it_saw_holds() {
    let mut fleet = Fleet::new();
    fleet.add_old(Clock::Off(0));
    fleet.add_old(Clock::Off(0));
    let tab = fleet
        .open_tab(0, WORKSPACE)
        .expect("the workspace is there");
    rounds(&mut fleet, 1);
    fleet.open_tab(0, WORKSPACE);
    assert!(fleet.move_to(0, tab, WORKSPACE));
    fleet.round(0);
    fleet.update(0);
    fleet.round(0);
    fleet.update(1);
    fleet.round(0);
    fleet.sync_shared(1);
    assert!(
        !fleet.device(1).on_loro(),
        "device 2's move waits to commit"
    );
    assert!(fleet.close(1, tab), "device 2 holds the tab");
    let ledger = fleet.finish().unwrap_or_else(|failure| panic!("{failure}"));
    assert!(ledger.is_empty(), "{ledger:?}");
    for at in 0..2 {
        assert!(!fleet.held(at).contains_key(&tab), "device {}", at + 1);
    }
}

/// Device 1 moves while the others stay on the shipped release, publishes
/// a tab in its `.loro` file, and opens another. Its next pass over the
/// folder writes only the stub over its `.json` file, which carries no
/// tab, and it then stops without keeping anything. The second tab was
/// never anywhere but its memory, so its loss is the crash's.
#[test]
fn a_tab_opened_before_a_stub_write_and_a_crash_is_lost_to_the_crash() {
    let mut fleet = Fleet::new();
    fleet.add_old(Clock::Off(0));
    fleet.add_old(Clock::Off(0));
    fleet.round(0);
    fleet.update(0);
    fleet.round(0);
    fleet.sync_shared(0);
    fleet
        .open_tab(0, WORKSPACE)
        .expect("the workspace is there");
    fleet.round(0);
    let tab = fleet
        .open_tab(0, WORKSPACE)
        .expect("the workspace is there");
    let shared = fleet.folder().shared();
    let loro_before = shared.loro_bytes_of(1);
    assert!(!shared.json_is_stub_of(1), "device 1's .json is old-format");
    fleet.sync_shared(0);
    assert!(shared.json_is_stub_of(1), "the pass wrote the stub");
    assert_eq!(shared.loro_bytes_of(1), loro_before, "and nothing else");
    fleet.crash(0);
    assert!(!fleet.held(0).contains_key(&tab), "the tab was unkept");
    let ledger = fleet.finish().unwrap_or_else(|failure| panic!("{failure}"));
    assert_eq!(
        ledger.get("open lost in a crash or reinstall"),
        Some(&1),
        "{ledger:?}"
    );
}

/// Device 1 updates, and once its move commits opens a tab and closes it
/// before its first exchange with the folder. That exchange reconciles and
/// publishes, and the device crashes before its profile keeps the close.
/// The profile still holds the tab and the move's old view, so the next
/// pass reconciles again: the close the first one published must hold.
#[test]
fn a_close_published_by_the_reconcile_holds_when_the_device_crashes() {
    let mut fleet = Fleet::new();
    for _ in 0..2 {
        fleet.add_old(Clock::Off(0));
    }
    let first = fleet
        .open_tab(0, WORKSPACE)
        .expect("the workspace is there");
    fleet.round(0);
    fleet.update(0);
    assert!(fleet.close(0, first), "device 1 holds the tab");
    fleet.sync_profile(0);
    let tab = fleet
        .open_tab(0, WORKSPACE)
        .expect("the workspace is there");
    fleet.round(0);
    assert!(fleet.close(0, tab), "device 1 holds the tab");
    fleet.sync_shared(0);
    fleet.crash(0);
    fleet.round(0);
    assert!(!fleet.held(0).contains_key(&tab), "the close holds");
    fleet.finish().unwrap_or_else(|failure| panic!("{failure}"));
}

/// The shipped release opens a tab and writes it into its `.json` file in
/// the folder, then loses power before its profile keeps it. It starts
/// again, and updates before any pass over the folder takes the tab back
/// from that file. The move begins from the profile, which never held the
/// tab: its loss is the crash's.
#[test]
fn a_tab_only_the_folder_kept_before_a_crash_and_an_update_is_lost_to_the_crash() {
    let mut fleet = Fleet::new();
    for clock in [
        Clock::Off(0),
        Clock::Off(0),
        Clock::Off(0),
        Clock::Off(-17_000),
    ] {
        fleet.add_old(clock);
    }
    let tab = fleet
        .open_tab(0, WORKSPACE)
        .expect("the workspace is there");
    fleet.sync_shared(0);
    fleet.crash(0);
    assert!(
        !fleet.held(0).contains_key(&tab),
        "the profile never kept it"
    );
    fleet.open_tab(0, WORKSPACE);
    fleet.set_clock(1, Clock::Off(-4 * DAY));
    fleet.round(1);
    let ledger = fleet.finish().unwrap_or_else(|failure| panic!("{failure}"));
    assert_eq!(
        ledger.get("open lost in a crash or reinstall"),
        Some(&1),
        "{ledger:?}"
    );
}

/// Device 2, on the shipped release, closes a tab and writes its file in
/// the folder, then stops without keeping its profile. Device 1 takes the
/// close from that file, so the close happened, and a tab brought back
/// after it is caught.
#[test]
fn a_shipped_release_close_shared_before_a_crash_that_comes_back_is_caught() {
    let mut fleet = Fleet::new();
    fleet.add_old(Clock::Off(0));
    fleet.add_old(Clock::Off(0));
    fleet.add_born_in_loro(Clock::Off(0));
    let tab = fleet
        .open_tab(0, WORKSPACE)
        .expect("the workspace is there");
    rounds(&mut fleet, 2);
    assert!(fleet.close(1, tab), "device 2 holds the tab");
    fleet.sync_shared(1);
    fleet.round(0);
    assert!(!fleet.held(0).contains_key(&tab), "device 1 took the close");
    fleet.crash(1);
    rounds(&mut fleet, 2);
    fleet.bring_back_unrecorded(2, tab, WORKSPACE);
    let failure = fleet.finish().expect_err("an old-format close came back");
    assert!(
        failure.contains("closed it on the shipped release"),
        "{failure}"
    );
}

/// A device on the shipped release set back four days opens a tab its
/// watermark already covers. The shipped release keeps it, and the move's
/// old view closes it: a known difference.
#[test]
fn a_tab_opened_under_a_clock_set_back_days_is_a_known_difference() {
    let mut fleet = Fleet::new();
    for _ in 0..3 {
        fleet.add_old(Clock::Off(0));
    }
    fleet.sync_shared(0);
    let tab = fleet
        .open_tab(0, WORKSPACE)
        .expect("the workspace is there");
    fleet.rename(0, tab, "Renamed");
    fleet.round(2);
    fleet.set_clock(2, Clock::Off(-4 * DAY));
    fleet.round(0);
    fleet.open_tab(2, WORKSPACE);
    fleet.round(2);
    fleet.rename(0, tab, "Renamed again");
    let ledger = fleet.finish().unwrap_or_else(|failure| panic!("{failure}"));
    assert_eq!(
        ledger.get("the move closed a write by a clock set back a day or more, which rc.14 keeps"),
        Some(&1),
        "{ledger:?}"
    );
}

/// A device installed again on the shipped release crashes, and then
/// loses its Workspace. The shipped release left to itself takes the
/// Workspace back, and the move does not: a known difference.
#[test]
fn a_workspace_a_reinstalled_copy_lost_after_a_crash_is_a_known_difference() {
    let mut fleet = Fleet::new();
    fleet.add_old(Clock::Off(0));
    fleet.add_old(Clock::Off(0));
    fleet.round(0);
    fleet.round(1);
    fleet.reinstall(0);
    fleet.crash(0);
    fleet.round(0);
    assert!(
        !fleet.held(0).contains_key(&WORKSPACE),
        "device 1 lost the Workspace"
    );
    fleet.round(0);
    fleet.update(1);
    fleet.update(0);
    fleet.round(1);
    fleet.round(1);
    let ledger = fleet.finish().unwrap_or_else(|failure| panic!("{failure}"));
    assert_eq!(
        ledger.get("rc.14 installed again and crashed lost a node rc.14 alone keeps"),
        Some(&1),
        "{ledger:?}"
    );
}
