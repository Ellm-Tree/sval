// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! Devices that synced on the shipped release update to this build, which
//! moves each document to Loro.

use std::collections::BTreeSet;

use fleet::{Device, Folder, NewDevice, OldDevice, Uuid, WORKSPACE};

fn tab(n: u128) -> Uuid {
    Uuid::from_u128(0x100 + n)
}

/// A host's whole pass at `now`: local, shared, local again.
fn round(device: &mut Device, now: u64) {
    for report in [
        device.sync_profile(now),
        device.sync_shared(now + 1),
        device.sync_profile(now + 2),
    ] {
        assert_eq!(report.errors, 0, "{report:?}");
    }
}

fn rounds(devices: &mut [&mut Device], from: u64) {
    for step in 0..3 {
        for (i, device) in devices.iter_mut().enumerate() {
            round(device, from + 10 * (step * 4 + i as u64));
        }
    }
}

/// Two devices on the shipped release that both hold `tabs`.
fn two_old(folder: &Folder, tabs: &[u128]) -> (Device, Device) {
    let mut a: Device = OldDevice::new(folder, 1).into();
    let mut b: Device = OldDevice::new(folder, 2).into();
    // A host's first pass reads the profile before anyone edits.
    a.sync_profile(1);
    b.sync_profile(1);
    for (i, n) in tabs.iter().enumerate() {
        a.open_tab(tab(*n), WORKSPACE, 10 + i as u64);
    }
    rounds(&mut [&mut a, &mut b], 100);
    assert_eq!(b.open_ids(), tabs.iter().map(|n| tab(*n)).collect());
    (a, b)
}

#[test]
fn a_tab_closed_on_the_shipped_release_before_updating_closes_in_loro() {
    let folder = Folder::new();
    let (mut a, mut b) = two_old(&folder, &[1, 2]);
    a.update_to_loro();
    rounds(&mut [&mut a], 1_000);

    b.close(tab(1));
    rounds(&mut [&mut b], 2_000);
    b.update_to_loro();
    rounds(&mut [&mut b, &mut a], 3_000);

    assert_eq!(a.open_ids(), BTreeSet::from([tab(2)]));
    assert_eq!(b.open_ids(), BTreeSet::from([tab(2)]));
}

#[test]
fn the_shipped_release_run_again_on_a_moved_profile_and_updated_again_loses_nothing() {
    let folder = Folder::new();
    let (mut a, mut b) = two_old(&folder, &[1, 2, 3]);
    a.update_to_loro();
    b.update_to_loro();
    rounds(&mut [&mut a, &mut b], 1_000);

    // A goes back to the shipped release, which reads its old files.
    a.downgrade();
    rounds(&mut [&mut a], 2_000);
    assert_eq!(a.open_ids(), BTreeSet::from([tab(1), tab(2), tab(3)]));
    a.close(tab(1));
    a.open_tab(tab(4), WORKSPACE, 2_100);
    a.rename(tab(2), "Renamed on the shipped release", 2_101);
    rounds(&mut [&mut a], 2_200);

    a.update_to_loro();
    rounds(&mut [&mut a, &mut b], 3_000);
    let open = BTreeSet::from([tab(2), tab(3), tab(4)]);
    assert_eq!(a.open_ids(), open);
    assert_eq!(b.open_ids(), open);
    assert_eq!(
        b.name_of(tab(2)).as_deref(),
        Some("Renamed on the shipped release")
    );
}

/// Passes over the folder and the profile until the device has moved and
/// met the folder, whatever each pass reports.
fn move_to_loro(device: &mut Device, from: u64) -> usize {
    device.update_to_loro();
    move_to_loro_updated(device, from)
}

/// [`move_to_loro`] for a device already updated.
fn move_to_loro_updated(device: &mut Device, from: u64) -> usize {
    let mut errors = 0;
    for step in 0..4 {
        let now = from + 10 * step;
        errors += device.sync_profile(now).errors;
        errors += device.sync_shared(now + 1).errors;
        errors += device.sync_profile(now + 2).errors;
    }
    errors
}

/// The tab a test closes, whose id sorts after every tab B opens, so a
/// seed that writes in id order writes it last.
const LATE: u128 = 900;

/// Opens tabs 101 to 200 on `device`, kept to its profile, so a seed of
/// its document writes many values before [`LATE`]'s.
fn open_many(device: &mut Device, from: u64) {
    for n in 101..=200 {
        device.open_tab(tab(n), WORKSPACE, from + n as u64);
    }
    device.sync_profile(from + 300);
}

/// A moves first and closes a tab in Loro. B, on the shipped release, opens
/// many tabs, then moves while A's file in the folder is unreadable or not
/// yet listed.
fn b_moves_while_a_file_lags(listed: bool) -> (Device, Device, usize) {
    let folder = Folder::new();
    let (mut a, mut b) = two_old(&folder, &[LATE]);
    a.update_to_loro();
    rounds(&mut [&mut a], 1_000);
    a.close(tab(LATE));
    rounds(&mut [&mut a], 2_000);
    open_many(&mut b, 3_000);
    if listed {
        folder.shared().break_loro_of(1);
    } else {
        folder.shared().hide_loro_of(1);
    }
    let errors = move_to_loro(&mut b, 4_000);
    folder.shared().reveal();
    rounds(&mut [&mut a, &mut b], 5_000);
    (a, b, errors)
}

#[test]
fn a_close_in_a_peer_file_not_yet_listed_holds_over_a_late_move() {
    let (a, b, _) = b_moves_while_a_file_lags(false);
    for device in [&a, &b] {
        assert!(!device.open_ids().contains(&tab(LATE)), "the close holds");
        assert_eq!(device.open_ids().len(), 100);
    }
}

#[test]
fn a_move_waits_for_a_peer_file_it_cannot_read() {
    let (a, b, errors) = b_moves_while_a_file_lags(true);
    assert!(errors > 0, "the unreadable file is reported");
    for device in [&a, &b] {
        assert!(!device.open_ids().contains(&tab(LATE)), "the close holds");
        assert_eq!(device.open_ids().len(), 100);
    }
}

#[test]
fn a_close_made_on_the_shipped_release_before_the_first_move_holds_after_its_stub() {
    let folder = Folder::new();
    let (mut a, mut b) = two_old(&folder, &[1, 2]);
    a.close(tab(1));
    round(&mut a, 1_000);
    a.update_to_loro();
    rounds(&mut [&mut a], 2_000);
    // The stub replaces A's `.json` before B reads it.
    folder.shared().stub_json_of(1);
    round(&mut b, 3_000);
    assert!(b.open_ids().contains(&tab(1)), "B never saw the close");

    move_to_loro(&mut b, 4_000);
    rounds(&mut [&mut a, &mut b], 5_000);
    for device in [&a, &b] {
        assert_eq!(device.open_ids(), BTreeSet::from([tab(2)]));
    }
}

#[test]
fn a_close_holds_over_a_rename_when_two_devices_move_at_once() {
    let folder = Folder::new();
    let (mut a, mut b) = two_old(&folder, &[1, LATE]);
    b.rename(tab(LATE), "Renamed on B before it moved", 1_000);
    open_many(&mut b, 1_001);
    // Neither sees the other's Loro file until both have moved.
    folder.shared().hide_loro_of(1);
    folder.shared().hide_loro_of(2);
    move_to_loro(&mut a, 2_000);
    move_to_loro(&mut b, 2_000);
    a.close(tab(LATE));
    rounds(&mut [&mut a], 3_000);
    folder.shared().reveal();
    rounds(&mut [&mut a, &mut b], 4_000);
    for device in [&a, &b] {
        assert!(device.open_ids().contains(&tab(1)));
        assert!(!device.open_ids().contains(&tab(LATE)));
    }
}

#[test]
fn a_rename_made_in_loro_holds_over_a_concurrent_seed() {
    let folder = Folder::new();
    let (mut a, mut b) = two_old(&folder, &[1, LATE]);
    a.update_to_loro();
    rounds(&mut [&mut a], 1_000);
    a.rename(tab(LATE), "Renamed on A in Loro", 1_100);
    rounds(&mut [&mut a], 1_200);
    open_many(&mut b, 1_300);
    folder.shared().hide_loro_of(1);
    move_to_loro(&mut b, 2_000);
    folder.shared().reveal();
    rounds(&mut [&mut a, &mut b], 3_000);
    for device in [&a, &b] {
        assert_eq!(
            device.name_of(tab(LATE)).as_deref(),
            Some("Renamed on A in Loro")
        );
    }
}

const DAY: u64 = 24 * 60 * 60 * 1000;

/// A device whose move waits on a damaged file keeps syncing in the old
/// format with a device on the shipped release.
#[test]
fn a_move_held_back_by_a_damaged_file_still_syncs_with_the_shipped_release() {
    let folder = Folder::new();
    let (mut old, mut b) = two_old(&folder, &[1]);
    folder.shared().damage_loro_of(3);
    let errors = move_to_loro(&mut b, 1_000);
    assert!(errors > 0, "the damaged file is reported");
    old.open_tab(tab(2), WORKSPACE, 2_000);
    b.open_tab(tab(3), WORKSPACE, 2_001);
    for from in [3_000, 4_000] {
        for (i, device) in [&mut old, &mut b].into_iter().enumerate() {
            let now = from + 10 * i as u64;
            device.sync_profile(now);
            device.sync_shared(now + 1);
            device.sync_profile(now + 2);
        }
    }
    let all = BTreeSet::from([tab(1), tab(2), tab(3)]);
    assert_eq!(old.open_ids(), all);
    assert_eq!(b.open_ids(), all);
}

/// Two devices move at once, neither seeing the other's file: the newer
/// rename made on the shipped release wins over the older name the other
/// carried, though that one's seed outranks it in Loro's order.
#[test]
fn a_newer_rename_from_the_shipped_release_wins_when_two_devices_move_at_once() {
    let folder = Folder::new();
    let (mut a, mut b) = two_old(&folder, &[1, LATE]);
    // A's tabs stay in its profile until it has moved, so its seed makes
    // many more operations than B's and outranks it in Loro's order.
    open_many(&mut a, 500);
    folder.shared().hide_loro_of(1);
    folder.shared().hide_loro_of(2);
    a.update_to_loro();
    a.sync_profile(900);
    a.sync_profile(901);
    move_to_loro_updated(&mut a, 1_000);
    b.rename(tab(LATE), "Renamed on B", 2_000);
    rounds(&mut [&mut b], 2_100);
    move_to_loro(&mut b, 3_000);
    folder.shared().reveal();
    rounds(&mut [&mut a, &mut b], 4_000);
    for device in [&a, &b] {
        assert_eq!(device.name_of(tab(LATE)).as_deref(), Some("Renamed on B"));
        assert!(device.open_ids().contains(&tab(150)));
    }
}

/// A device that moves more than 30 days after the first keeps the close
/// the first made before it moved, and the first mover's backup stays while
/// a device on the shipped release remains.
#[test]
fn a_late_move_keeps_a_first_movers_close_after_thirty_days() {
    let folder = Folder::new();
    let (mut a, mut b) = two_old(&folder, &[1, 2]);
    let mut old: Device = OldDevice::new(&folder, 4).into();
    rounds(&mut [&mut old, &mut a, &mut b], 50);
    a.close(tab(1));
    round(&mut a, 100);
    a.update_to_loro();
    a.set_timer_now(Some(1_800_000_000_000));
    rounds(&mut [&mut a], 1_000);
    folder.shared().stub_json_of(1);
    a.set_timer_now(Some(1_800_000_000_000 + 40 * DAY));
    rounds(&mut [&mut a, &mut old, &mut b], 2_000);
    assert!(folder.shared().has_premigration_of(1));

    move_to_loro(&mut b, 3_000);
    rounds(&mut [&mut a, &mut b], 4_000);
    assert!(!b.open_ids().contains(&tab(1)));
    assert!(b.open_ids().contains(&tab(2)));
}

/// A closes nothing; B closes a tab on the shipped release after A moved,
/// then moves itself. Neither saw the other's Loro file until both had
/// moved, so B's close is only in B's old view.
fn b_closes_on_the_shipped_release_while_a_has_moved(delete_backup: bool) -> (Device, Device) {
    let folder = Folder::new();
    let (mut a, mut b) = two_old(&folder, &[1, 2]);
    folder.shared().hide_loro_of(1);
    folder.shared().hide_loro_of(2);
    move_to_loro(&mut a, 1_000);
    b.close(tab(1));
    round(&mut b, 2_000);
    move_to_loro(&mut b, 3_000);
    if delete_backup {
        folder.shared().delete_premigration_of(2);
    }
    folder.shared().reveal();
    rounds(&mut [&mut a, &mut b], 4_000);
    (a, b)
}

#[test]
fn a_close_made_on_the_shipped_release_holds_when_both_move_unseen() {
    let (a, b) = b_closes_on_the_shipped_release_while_a_has_moved(false);
    for device in [&a, &b] {
        assert_eq!(device.open_ids(), BTreeSet::from([tab(2)]));
    }
}

#[test]
fn a_close_made_on_the_shipped_release_holds_without_its_devices_backup() {
    let (a, b) = b_closes_on_the_shipped_release_while_a_has_moved(true);
    for device in [&a, &b] {
        assert_eq!(device.open_ids(), BTreeSet::from([tab(2)]));
    }
}

/// C, A and B rename one tab on the shipped release, oldest first, and move
/// unseen by each other. C and A meet first, then B's file arrives at
/// `first` and later at the other. The newest name wins everywhere.
///
/// D stays on the shipped release, so the folder lists a file in the old
/// format throughout. Without it, C and A, finding no old-format file and
/// no file of B's, delete the old-format marks before B's file arrives,
/// and "A middle" then reads as a name given in Loro, which no old-format
/// name outranks.
fn three_renames_meet(b_meets_a_first: bool) {
    let folder = Folder::new();
    let mut a: Device = OldDevice::new(&folder, 1).into();
    let mut b: Device = OldDevice::new(&folder, 2).into();
    let mut c: Device = OldDevice::new(&folder, 3).into();
    let mut d: Device = OldDevice::new(&folder, 4).into();
    a.open_tab(tab(1), WORKSPACE, 10);
    rounds(&mut [&mut a, &mut b, &mut c, &mut d], 100);
    c.rename(tab(1), "C oldest", 1_000);
    c.sync_profile(1_001);
    a.rename(tab(1), "A middle", 1_100);
    a.sync_profile(1_101);
    b.rename(tab(1), "B newest", 1_200);
    b.sync_profile(1_201);
    for n in 1..=3 {
        folder.shared().hide_loro_of(n);
    }
    move_to_loro(&mut c, 2_000);
    move_to_loro(&mut a, 3_000);
    move_to_loro(&mut b, 4_000);
    folder.shared().reveal();
    // B's `.json` file holds its rename too, and the bridge would take it.
    folder.shared().hide_loro_of(2);
    folder.shared().hide_json_of(2);
    rounds(&mut [&mut c, &mut a], 5_000);
    assert_eq!(a.name_of(tab(1)).as_deref(), Some("A middle"));
    folder.shared().reveal();
    if b_meets_a_first {
        rounds(&mut [&mut a, &mut b, &mut c], 6_000);
    } else {
        rounds(&mut [&mut c, &mut b, &mut a], 6_000);
    }
    for device in [&a, &b, &c] {
        assert_eq!(device.name_of(tab(1)).as_deref(), Some("B newest"));
    }
}

#[test]
fn the_newest_of_three_old_names_wins_when_it_meets_the_first() {
    three_renames_meet(true);
}

#[test]
fn the_newest_of_three_old_names_wins_when_it_meets_the_second() {
    three_renames_meet(false);
}

/// A and D move first. P closes X on the shipped release, then moves, so
/// its recorded view lacks X. B, which still holds X, moves seeing neither
/// P's files nor A's since P moved, and D, idle until then, takes in all
/// three and closes X. P and A then trim past D, quiet, without seeing B
/// or D, and B rebases onto their files: its replay adds X again under a
/// peer that is no seed. Returns the folder, B and D after B's rebase.
fn b_rebases_onto_a_view_it_lacked() -> (Folder, Device, Device) {
    let folder = Folder::new();
    let mut a: Device = OldDevice::new(&folder, 1).into();
    let mut b: Device = OldDevice::new(&folder, 2).into();
    let mut p: Device = OldDevice::new(&folder, 3).into();
    let mut d: Device = OldDevice::new(&folder, 4).into();
    a.open_tab(tab(1), WORKSPACE, 10);
    rounds(&mut [&mut a, &mut b, &mut p, &mut d], 100);
    move_to_loro(&mut a, 1_000);
    move_to_loro(&mut d, 1_100);
    rounds(&mut [&mut a, &mut d], 1_200);
    let stale = folder.shared().loro_of(1);
    b.open_tab(tab(LATE), WORKSPACE, 2_000);
    open_many(&mut b, 2_001);
    rounds(&mut [&mut b, &mut p], 2_500);
    assert!(p.open_ids().contains(&tab(LATE)));
    p.close(tab(LATE));
    p.sync_profile(2_900);
    move_to_loro(&mut p, 3_000);
    rounds(&mut [&mut p, &mut a], 3_500);
    folder.shared().hide_loro_of(3);
    folder.shared().hide_json_of(3);
    folder.shared().serve_stale_loro_of(1, stale);
    move_to_loro(&mut b, 4_000);
    folder.shared().reveal();
    assert!(b.open_ids().contains(&tab(LATE)), "B's seed holds X");
    round(&mut d, 5_000);
    assert!(!d.open_ids().contains(&tab(LATE)), "P's view closes X on D");
    folder.shared().hide_loro_of(2);
    folder.shared().hide_loro_of(4);
    for (at, from) in [(6_000, 6_000), (6_000 + 31 * DAY, 7_000)] {
        p.set_timer_now(Some(at));
        a.set_timer_now(Some(at));
        rounds(&mut [&mut p, &mut a], from);
    }
    folder.shared().reveal();
    folder.shared().hide_loro_of(4);
    round(&mut b, 8_000);
    folder.shared().reveal();
    (folder, b, d)
}

/// A rebase onto a file that records an old view the device lacked closes
/// what that view closes, though importing the file again brings no view.
#[test]
fn a_rebase_onto_an_old_view_it_lacked_closes_what_the_view_closed() {
    let (_, b, _) = b_rebases_onto_a_view_it_lacked();
    assert!(!b.open_ids().contains(&tab(LATE)), "P's close holds on B");
    assert!(b.open_ids().contains(&tab(150)));
}

/// A device that already holds both views and closed X keeps it closed
/// when the rebased device's file, whose replay added X again, arrives.
#[test]
fn a_rebased_replay_never_reopens_a_tab_a_third_device_closed() {
    let (folder, _, mut d) = b_rebases_onto_a_view_it_lacked();
    folder.shared().hide_loro_of(1);
    folder.shared().hide_loro_of(3);
    round(&mut d, 9_000);
    folder.shared().reveal();
    assert!(!d.open_ids().contains(&tab(LATE)), "X stays closed on D");
    assert!(d.open_ids().contains(&tab(150)));
}

/// B moves, and closes a tab after its profile holds the move but before it
/// has met the folder, while A, on the shipped release, still holds the
/// tab. A's file must not bring it back, before A moves or after.
#[test]
fn a_tab_closed_between_the_move_and_the_first_exchange_stays_closed() {
    let folder = Folder::new();
    let (mut a, mut b) = two_old(&folder, &[1, 2]);
    b.update_to_loro();
    b.sync_profile(1_000);
    round(&mut b, 1_010);
    let loro_in = |paths: Vec<String>| paths.iter().any(|path| path.ends_with(".loro"));
    assert!(
        loro_in(folder.profile(2).paths()),
        "the profile holds the move"
    );
    assert!(
        !loro_in(folder.shared().paths()),
        "B has not met the folder"
    );
    b.close(tab(1));
    rounds(&mut [&mut b, &mut a], 2_000);
    assert_eq!(b.open_ids(), BTreeSet::from([tab(2)]));
    move_to_loro(&mut a, 3_000);
    rounds(&mut [&mut a, &mut b], 4_000);
    for device in [&a, &b] {
        assert_eq!(device.open_ids(), BTreeSet::from([tab(2)]));
    }
}

/// A opens a tab on the shipped release and publishes it, passing only over
/// the folder, then closes it, and both devices move, so no pass of A's has
/// read back a file of its own that holds the tab. B, which takes A's older
/// file from the folder as it moves, must not bring the tab back.
#[test]
fn a_tab_closed_by_the_device_that_opened_it_stays_closed_after_its_move() {
    let folder = Folder::new();
    let mut a: Device = OldDevice::new(&folder, 1).into();
    let mut b: Device = OldDevice::new(&folder, 2).into();
    a.sync_profile(10);
    b.sync_profile(20);
    a.open_tab(tab(1), WORKSPACE, 100);
    a.open_tab(tab(2), WORKSPACE, 101);
    a.sync_shared(110);
    a.close(tab(1));
    a.sync_profile(120);
    a.update_to_loro();
    b.update_to_loro();
    rounds(&mut [&mut a, &mut b], 1_000);
    rounds(&mut [&mut a, &mut b], 2_000);
    for device in [&a, &b] {
        assert_eq!(device.open_ids(), BTreeSet::from([tab(2)]));
    }
}

/// A moves while C, born in Loro, is quiet for over a month, so A trims
/// past C's file. C then opens a tab and takes in A's file, and A starts
/// again before it has met the folder. Neither file imports into a fresh
/// document after the other, only before it, so the move takes them in the
/// order that imports both, and every device ends with C's tab.
#[test]
fn a_move_takes_in_files_trimmed_at_different_versions() {
    let folder = Folder::new();
    let mut t = 1_800_000_000_000;
    let mut a: Device = OldDevice::new(&folder, 1).into();
    let mut b: Device = OldDevice::new(&folder, 2).into();
    let mut c: Device = NewDevice::resume_moving(&folder, 3).into();
    // Every device on this build reads timer time, which here
    // is the real time each pass runs at.
    fn pass(device: &mut Device, now: u64, shared: bool) {
        if let Device::New(_) = device {
            device.set_timer_now(Some(now));
        }
        if shared {
            device.sync_shared(now);
        } else {
            device.sync_profile(now);
        }
    }
    fn whole(device: &mut Device, now: u64) {
        pass(device, now, false);
        pass(device, now + 1, true);
        pass(device, now + 2, false);
    }
    for device in [&mut a, &mut b, &mut c] {
        t += 10;
        pass(device, t, false);
    }
    pass(&mut a, t + 10, true);
    a.sync_profile(t + 20);
    a.update_to_loro();
    pass(&mut a, t + 30, false);
    whole(&mut a, t + 40);
    pass(&mut a, t + 50, true);
    whole(&mut c, t + 60);
    t += 40 * DAY;
    c.open_tab(tab(1), WORKSPACE, t);
    a = NewDevice::resume_moving(&folder, 1).into();
    pass(&mut a, t + 10, false);
    t += 80 * DAY;
    whole(&mut c, t);
    b.sync_profile(t + 10);
    b.update_to_loro();
    for _ in 0..6 {
        for device in [&mut a, &mut b, &mut c] {
            t += 10;
            whole(device, t);
        }
    }
    for device in [&a, &b, &c] {
        assert!(device.open_ids().contains(&tab(1)));
    }
}

/// The friend's Mac, four days fast, updates while a peer's file it lists
/// will not read yet, so its move waits and its passes over the folder run
/// the old format. Its clock is then put right, and tabs it opens carry
/// stamps under the watermarks the old devices hold for it. Those tabs were
/// born in Loro, and they stay, on the Mac and on every device once all
/// have moved.
#[test]
fn tabs_opened_while_a_fast_macs_move_waits_survive_its_clock_put_right() {
    const FAST: u64 = 4 * DAY;
    let t = 1_800_000_000_000;
    let folder = Folder::new();
    let mut mac: Device = OldDevice::new(&folder, 1).into();
    let mut b: Device = OldDevice::new(&folder, 2).into();
    let mut c: Device = OldDevice::new(&folder, 3).into();
    mac.sync_profile(t + FAST);
    b.sync_profile(t);
    c.sync_profile(t);
    mac.open_tab(tab(1), WORKSPACE, t + FAST + 10);
    for step in 0..2 {
        let now = t + 100 * step;
        round(&mut mac, now + FAST);
        round(&mut b, now + 10);
        round(&mut c, now + 20);
    }
    move_to_loro(&mut c, t + 1_000);
    folder.shared().break_loro_of(3);
    let errors = move_to_loro(&mut mac, t + FAST + 2_000);
    assert!(errors > 0, "C's file holds the move back");
    // The clock is put right.
    mac.open_tab(tab(2), WORKSPACE, t + 3_000);
    mac.open_tab(tab(3), WORKSPACE, t + 3_001);
    for step in 0..3 {
        let now = t + 4_000 + 100 * step;
        mac.sync_profile(now);
        mac.sync_shared(now + 1);
        mac.sync_profile(now + 2);
        round(&mut b, now + 10);
    }
    for n in [2, 3] {
        assert!(mac.open_ids().contains(&tab(n)), "tab {n} stays on the Mac");
    }
    folder.shared().reveal();
    move_to_loro(&mut b, t + 6_000);
    rounds(&mut [&mut mac, &mut b, &mut c], t + 7_000);
    for device in [&mac, &b, &c] {
        for n in [1, 2, 3] {
            assert!(device.open_ids().contains(&tab(n)), "tab {n}");
        }
    }
}

/// B opens a tab, A takes it, and B closes it and publishes the close.
/// Both are then installed again under their kept ids, and update. What
/// B's earlier copy closed lives in its old `.json` file, which the stub
/// replaces, and in no view, since B's new copy held none of its earlier
/// writes. The close holds after the stub.
#[test]
fn a_close_an_earlier_copy_made_holds_after_a_reinstall_and_the_stub() {
    let folder = Folder::new();
    let mut a: Device = OldDevice::new(&folder, 1).into();
    let mut b: Device = OldDevice::new(&folder, 2).into();
    a.sync_profile(400);
    b.sync_profile(400);
    a.open_tab(tab(1), WORKSPACE, 500);
    b.open_tab(tab(2), WORKSPACE, 501);
    round(&mut b, 600);
    b.close(tab(2));
    round(&mut a, 700);
    assert!(a.open_ids().contains(&tab(2)));
    let reinstall = |device: &mut Device, number: u8, now: u64| {
        folder.profile(number).clear();
        *device = OldDevice::resume(&folder, number).into();
        device.sync_profile(now);
    };
    reinstall(&mut a, 1, 800);
    round(&mut b, 900);
    reinstall(&mut b, 2, 1_000);
    a.sync_profile(1_100);
    a.update_to_loro();
    a.sync_profile(1_110);
    b.sync_profile(1_200);
    b.update_to_loro();
    b.sync_profile(1_210);
    for step in 0..10 {
        rounds(&mut [&mut a, &mut b], 2_000 + 100 * step);
        for device in [&a, &b] {
            assert!(!device.open_ids().contains(&tab(2)), "B's close holds");
        }
    }
}

/// A is installed again under its kept id and updates; its first pass
/// over the folder takes its earlier tabs back, as the shipped release
/// does, and its move keeps them.
#[test]
fn a_reinstalled_device_keeps_the_tabs_it_takes_back_as_it_moves() {
    let folder = Folder::new();
    let mut a: Device = OldDevice::new(&folder, 1).into();
    a.sync_profile(100);
    a.open_tab(tab(1), WORKSPACE, 200);
    round(&mut a, 300);
    folder.profile(1).clear();
    a = OldDevice::resume(&folder, 1).into();
    a.sync_profile(400);
    a.update_to_loro();
    a.sync_profile(500);
    a.sync_shared(510);
    for step in 0..3 {
        round(&mut a, 600 + 10 * step);
    }
    assert!(a.open_ids().contains(&tab(1)));
    assert_eq!(a.parent_of(tab(1)), Some(WORKSPACE));
}
