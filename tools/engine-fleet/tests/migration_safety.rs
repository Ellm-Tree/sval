// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! A move to Loro that stops partway, the way back to the old format, and a
//! moved device's own file in the folder that stops opening (Loro sync spec,
//! "Keeping the old data safe").

use std::collections::BTreeSet;

use fleet::{Device, Fault, Folder, OldDevice, Store, Uuid, WORKSPACE};

fn tab(n: u128) -> Uuid {
    Uuid::from_u128(0x100 + n)
}

fn ids(tabs: &[u128]) -> BTreeSet<Uuid> {
    tabs.iter().map(|n| tab(*n)).collect()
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

/// Devices `1..=count` on the shipped release, which all hold `tabs`.
fn old_fleet(folder: &Folder, count: u8, tabs: &[u128]) -> Vec<Device> {
    let mut devices: Vec<Device> = (1..=count)
        .map(|number| OldDevice::new(folder, number).into())
        .collect();
    for device in &mut devices {
        device.sync_profile(1);
    }
    for (i, n) in tabs.iter().enumerate() {
        devices[0].open_tab(tab(*n), WORKSPACE, 10 + i as u64);
    }
    let mut all: Vec<&mut Device> = devices.iter_mut().collect();
    rounds(&mut all, 100);
    for device in &devices {
        assert_eq!(device.open_ids(), ids(tabs));
    }
    devices
}

/// Device `number`'s own files from before its move, in the profile and
/// the shared folder.
struct OldFiles {
    profile: Vec<u8>,
    shared: Vec<u8>,
}

impl OldFiles {
    fn of(folder: &Folder, number: u8) -> Self {
        Self {
            profile: folder
                .profile(number)
                .json_of(number)
                .expect("the device has a profile file"),
            shared: folder
                .shared()
                .json_of(number)
                .expect("the device has a folder file"),
        }
    }

    /// Every copy of the old files is the bytes from before the move: the
    /// profile's `.json` file, never written again, each `.premigration`
    /// copy, and the folder's `.json` file until the stub replaces it.
    fn assert_unchanged(&self, folder: &Folder, number: u8, case: &str) {
        let profile = folder.profile(number);
        assert_eq!(
            profile.json_of(number).as_deref(),
            Some(self.profile.as_slice()),
            "{case}: the profile's .json file"
        );
        if let Some(copy) = profile.premigration_of(number) {
            assert_eq!(copy, self.profile, "{case}: the profile's copy");
        }
        let shared = folder.shared();
        if let Some(copy) = shared.premigration_of(number) {
            assert_eq!(copy, self.shared, "{case}: the folder's copy");
        }
        if !shared.json_is_stub_of(number) {
            assert_eq!(
                shared.json_of(number).as_deref(),
                Some(self.shared.as_slice()),
                "{case}: the folder's .json file"
            );
        } else {
            assert!(
                shared.premigration_of(number).is_some(),
                "{case}: the stub replaced a file kept nowhere else"
            );
        }
    }
}

/// Device `a`'s passes while it moves, each as a host runs them, at `from`
/// on. When `store`'s armed fault strikes, the device starts again, as
/// after a crash, under a new Loro peer.
fn move_through(a: &mut Device, store: &Store, from: u64) {
    let mut peer = 100;
    let mut restarted = false;
    for step in 0..6 {
        for (offset, profile) in [(0, true), (1, false), (2, true)] {
            let now = from + 10 * step + offset;
            let pass = if profile {
                a.try_sync_profile(now)
            } else {
                a.try_sync_shared(now)
            };
            if !restarted && (store.fault_struck() || pass.is_err()) {
                restarted = true;
                peer += 1;
                a.restart(peer);
                break;
            }
            pass.expect("only the armed fault fails a pass");
        }
    }
}

/// How many writes device 1's move makes to its profile and to the shared
/// folder, without a fault.
fn writes_of_a_move() -> (usize, usize) {
    let folder = Folder::new();
    let mut fleet = old_fleet(&folder, 2, &[1, 2, 3]);
    let (profile, shared) = (folder.profile(1), folder.shared());
    let before = (profile.writes(), shared.writes());
    fleet[0].update_to_loro_with_peer(10);
    move_through(&mut fleet[0], &profile, 1_000);
    (profile.writes() - before.0, shared.writes() - before.1)
}

#[test]
fn migration_survives_a_stop_at_every_pass() {
    let (profile_writes, shared_writes) = writes_of_a_move();
    assert!(profile_writes >= 2, "a backup and the commit");
    assert!(shared_writes >= 3, "a backup, the .loro file and the stub");
    let mut cases = 0;
    for shared in [false, true] {
        let count = if shared {
            shared_writes
        } else {
            profile_writes
        };
        for nth in 0..count {
            for fault in [Fault::StopAfter, Fault::Lost, Fault::Error] {
                let case = format!(
                    "{fault:?} at write {nth} to the {}",
                    if shared { "folder" } else { "profile" }
                );
                let folder = Folder::new();
                let mut fleet = old_fleet(&folder, 2, &[1, 2, 3]);
                let old = OldFiles::of(&folder, 1);
                let store = if shared {
                    folder.shared()
                } else {
                    folder.profile(1)
                };
                let [a, b] = &mut fleet[..] else {
                    unreachable!()
                };
                a.update_to_loro_with_peer(10);
                store.fault_at(nth, fault);
                move_through(a, &store, 1_000);
                assert!(store.fault_struck(), "{case}: the fault struck");
                old.assert_unchanged(&folder, 1, &case);

                // The device syncs: what each side does reaches the other.
                rounds(&mut [&mut *a, &mut *b], 2_000);
                a.open_tab(tab(4), WORKSPACE, 3_000);
                b.open_tab(tab(5), WORKSPACE, 3_001);
                b.close(tab(1));
                rounds(&mut [&mut *a, &mut *b], 4_000);
                assert!(a.on_loro() && !a.waits_to_meet_folder(), "{case}");
                assert_eq!(a.open_ids(), ids(&[2, 3, 4, 5]), "{case}");
                b.update_to_loro_with_peer(20);
                rounds(&mut [&mut *a, &mut *b], 5_000);
                assert_eq!(b.open_ids(), ids(&[2, 3, 4, 5]), "{case}");
                old.assert_unchanged(&folder, 1, &case);
                cases += 1;
            }
        }
    }
    assert_eq!(cases, 3 * (profile_writes + shared_writes));
}

/// Device 1 of `fleet` moves to Loro and meets the folder.
fn move_first(fleet: &mut [Device], peer: u64, from: u64) {
    fleet[0].update_to_loro_with_peer(peer);
    let mut all: Vec<&mut Device> = fleet.iter_mut().collect();
    rounds(&mut all, from);
    rounds(&mut all, from + 1_000);
    assert!(fleet[0].on_loro() && !fleet[0].waits_to_meet_folder());
}

#[test]
fn restore_returns_the_device_to_before_the_update() {
    let folder = Folder::new();
    let mut fleet = old_fleet(&folder, 2, &[1, 2, 3]);
    let old = OldFiles::of(&folder, 1);
    move_first(&mut fleet, 10, 1_000);
    assert!(folder.shared().json_is_stub_of(1));
    assert!(!folder.profile(1).loro_files_of(1).is_empty());

    fleet[0].restore_from_before_update(11);

    for store in [folder.profile(1), folder.shared()] {
        assert!(store.loro_files_of(1).is_empty(), "no Loro file is left");
    }
    assert_eq!(folder.profile(1).json_of(1), Some(old.profile.clone()));
    assert_eq!(folder.shared().json_of(1), Some(old.shared.clone()));
    // The shipped release opens both again, and holds what it held.
    fleet[0].downgrade();
    let [a, b] = &mut fleet[..] else {
        unreachable!()
    };
    rounds(&mut [&mut *a, &mut *b], 5_000);
    for device in [&*a, &*b] {
        assert_eq!(device.open_ids(), ids(&[1, 2, 3]));
    }
    b.open_tab(tab(4), WORKSPACE, 6_000);
    rounds(&mut [&mut *a, &mut *b], 6_100);
    assert_eq!(a.open_ids(), ids(&[1, 2, 3, 4]));
}

#[test]
fn a_restored_device_migrates_again_cleanly() {
    let folder = Folder::new();
    let mut fleet = old_fleet(&folder, 3, &[1, 2, 3]);
    move_first(&mut fleet, 10, 1_000);
    fleet[1].update_to_loro_with_peer(20);
    {
        let mut all: Vec<&mut Device> = fleet.iter_mut().collect();
        rounds(&mut all, 3_000);
    }
    let [a, b, c] = &mut fleet[..] else {
        unreachable!()
    };
    // Since the first move: B, on Loro, opens and closes; C, on the shipped
    // release, opens and renames; A closes a tab, and its file in the
    // folder carries the close to B.
    b.open_tab(tab(10), WORKSPACE, 4_000);
    b.close(tab(1));
    c.open_tab(tab(11), WORKSPACE, 4_001);
    c.rename(tab(2), "Renamed on the shipped release", 4_002);
    a.close(tab(3));
    rounds(&mut [&mut *a, &mut *b, &mut *c], 5_000);
    assert_eq!(b.open_ids(), ids(&[2, 10, 11]));
    // A tab A opens after its last pass over the folder reached no other
    // device, and the restore loses it.
    a.open_tab(tab(12), WORKSPACE, 6_000);
    a.sync_profile(6_001);

    a.restore_from_before_update(30);
    rounds(&mut [&mut *a, &mut *b, &mut *c], 7_000);
    rounds(&mut [&mut *a, &mut *b, &mut *c], 8_000);

    assert!(a.on_loro() && !a.waits_to_meet_folder(), "A moved again");
    let open = ids(&[2, 10, 11]);
    for device in [&*a, &*b] {
        assert_eq!(device.open_ids(), open, "nothing lost, nothing back");
        assert_eq!(
            device.name_of(tab(2)).as_deref(),
            Some("Renamed on the shipped release")
        );
    }
    c.update_to_loro_with_peer(40);
    rounds(&mut [&mut *a, &mut *b, &mut *c], 9_000);
    for device in [&*a, &*b, &*c] {
        assert_eq!(device.open_ids(), open);
    }
}

#[test]
fn rc14_still_opens_a_migrated_profile() {
    let folder = Folder::new();
    let mut fleet = old_fleet(&folder, 2, &[1, 2, 3]);
    move_first(&mut fleet, 10, 1_000);
    // Changes made in Loro after the move live in the `.loro` file only.
    fleet[0].open_tab(tab(4), WORKSPACE, 3_000);
    round(&mut fleet[0], 3_001);

    fleet[0].downgrade();
    let report = fleet[0].sync_profile(4_000);
    assert_eq!(report.errors, 0, "{report:?}");
    assert!(!report.refused_write);
    assert_eq!(fleet[0].open_ids(), ids(&[1, 2, 3]));
}

#[test]
fn a_damaged_own_folder_file_is_republished_from_the_profile() {
    let folder = Folder::new();
    let mut fleet = old_fleet(&folder, 2, &[1, 2, 3]);
    move_first(&mut fleet, 10, 1_000);
    fleet[1].update_to_loro_with_peer(20);
    {
        let mut all: Vec<&mut Device> = fleet.iter_mut().collect();
        rounds(&mut all, 3_000);
    }
    let [a, b] = &mut fleet[..] else {
        unreachable!()
    };
    a.close(tab(1));
    b.open_tab(tab(4), WORKSPACE, 4_000);
    rounds(&mut [&mut *a, &mut *b], 4_100);

    folder.shared().damage_loro_of(1);
    // While A's file in the folder does not open, A writes nothing there,
    // and keeps working from its profile.
    a.open_tab(tab(5), WORKSPACE, 5_000);
    a.sync_profile(5_001);
    let report = a.sync_shared(5_002);
    assert!(report.errors > 0 || report.refused_write, "{report:?}");
    a.sync_profile(5_003);
    b.sync_profile(5_004);
    b.sync_shared(5_005);
    assert!(b.open_ids().contains(&tab(4)));

    // Ten minutes on, the host sets the file aside, and the next pass
    // publishes A's document again from its profile.
    folder.shared().set_aside_loro_of(1, 5_006);
    rounds(&mut [&mut *a, &mut *b], 6_000);
    assert!(folder.shared().shows_loro_of(1));
    for device in [&*a, &*b] {
        assert_eq!(device.open_ids(), ids(&[2, 3, 4, 5]));
    }
    b.close(tab(2));
    a.open_tab(tab(6), WORKSPACE, 7_000);
    rounds(&mut [&mut *a, &mut *b], 7_100);
    for device in [&*a, &*b] {
        assert_eq!(device.open_ids(), ids(&[3, 4, 5, 6]));
    }
}

/// A, B on Loro and C on the shipped release, after A's and B's moves, with
/// changes on each since: B opens 10 and closes 1, C opens 11, A closes 3
/// and opens 12, all published.
fn three_after_two_moves(folder: &Folder) -> Vec<Device> {
    let mut fleet = old_fleet(folder, 3, &[1, 2, 3]);
    move_first(&mut fleet, 10, 1_000);
    fleet[1].update_to_loro_with_peer(20);
    let mut all: Vec<&mut Device> = fleet.iter_mut().collect();
    rounds(&mut all, 3_000);
    let [a, b, c] = &mut fleet[..] else {
        unreachable!()
    };
    b.open_tab(tab(10), WORKSPACE, 4_000);
    b.close(tab(1));
    c.open_tab(tab(11), WORKSPACE, 4_001);
    a.close(tab(3));
    a.open_tab(tab(12), WORKSPACE, 4_002);
    rounds(&mut [&mut *a, &mut *b, &mut *c], 5_000);
    assert_eq!(b.open_ids(), ids(&[2, 10, 11, 12]));
    fleet
}

#[test]
fn a_restore_stopped_between_the_folder_and_the_profile_loses_nothing() {
    let folder = Folder::new();
    let mut fleet = three_after_two_moves(&folder);
    folder.shared().restore_from_before_update_of(1);
    assert!(!folder.shared().has_loro_of(1));
    assert!(folder.shared().has_old_json_of(1));
    // Sval stops before the profile half, and starts again on Loro.
    fleet[0].restart(31);
    let [a, b, c] = &mut fleet[..] else {
        unreachable!()
    };
    rounds(&mut [&mut *a, &mut *b, &mut *c], 6_000);
    rounds(&mut [&mut *a, &mut *b, &mut *c], 7_000);

    assert!(a.on_loro() && !a.waits_to_meet_folder(), "A stays moved");
    assert!(folder.shared().shows_loro_of(1), "A's .loro is back");
    assert!(folder.shared().json_is_stub_of(1), "and its stub");
    let open = ids(&[2, 10, 11, 12]);
    for device in [&*a, &*b] {
        assert_eq!(device.open_ids(), open, "nothing lost, nothing back");
    }
    c.update_to_loro_with_peer(40);
    rounds(&mut [&mut *a, &mut *b, &mut *c], 8_000);
    for device in [&*a, &*b, &*c] {
        assert_eq!(device.open_ids(), open);
    }
}

#[test]
fn a_restore_that_fails_before_the_restart_leaves_the_device_moved() {
    let folder = Folder::new();
    let mut fleet = three_after_two_moves(&folder);
    // Both halves land, and Sval goes on with what it holds in memory, as
    // after a restore that failed on a later document.
    folder.shared().restore_from_before_update_of(1);
    folder.profile(1).restore_from_before_update_of(1);
    let [a, b, c] = &mut fleet[..] else {
        unreachable!()
    };
    a.open_tab(tab(13), WORKSPACE, 5_500);
    rounds(&mut [&mut *a, &mut *b, &mut *c], 6_000);
    rounds(&mut [&mut *a, &mut *b, &mut *c], 7_000);

    assert!(a.on_loro() && !a.waits_to_meet_folder(), "A is moved again");
    assert!(folder.shared().shows_loro_of(1));
    let open = ids(&[2, 10, 11, 12, 13]);
    for device in [&*a, &*b] {
        assert_eq!(device.open_ids(), open, "nothing lost, nothing back");
    }
    // A restart reads the profile, which holds all of it.
    a.restart(32);
    rounds(&mut [&mut *a, &mut *b, &mut *c], 8_000);
    assert_eq!(a.open_ids(), open);
}
