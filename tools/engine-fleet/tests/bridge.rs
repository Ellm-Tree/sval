// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! Devices that moved to Loro take in what devices still on the shipped
//! release do, while those devices keep syncing with each other.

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

/// Passes over the folder and the profile until the device has moved and
/// met the folder.
fn move_to_loro(device: &mut Device, from: u64) {
    device.update_to_loro();
    for step in 0..4 {
        round(device, from + 10 * step);
    }
}

/// Devices 1, 2 and 3 on the shipped release, all holding `tabs`, with
/// devices 1 and 2 then moved to Loro and device 3 left on the release.
fn two_moved_one_old(folder: &Folder, tabs: &[u128]) -> (Device, Device, Device) {
    let mut a: Device = OldDevice::new(folder, 1).into();
    let mut b: Device = OldDevice::new(folder, 2).into();
    let mut c: Device = OldDevice::new(folder, 3).into();
    for (i, n) in tabs.iter().enumerate() {
        a.open_tab(tab(*n), WORKSPACE, 10 + i as u64);
    }
    rounds(&mut [&mut a, &mut b, &mut c], 100);
    move_to_loro(&mut a, 1_000);
    move_to_loro(&mut b, 1_100);
    rounds(&mut [&mut a, &mut b, &mut c], 2_000);
    let held: BTreeSet<Uuid> = tabs.iter().map(|n| tab(*n)).collect();
    for device in [&a, &b, &c] {
        assert_eq!(device.open_ids(), held);
    }
    (a, b, c)
}

#[test]
fn an_old_device_new_tab_reaches_loro_devices() {
    let folder = Folder::new();
    let (mut a, mut b, mut c) = two_moved_one_old(&folder, &[1]);
    c.open_tab(tab(2), WORKSPACE, 3_000);
    rounds(&mut [&mut c, &mut a, &mut b], 3_100);
    for device in [&a, &b] {
        assert_eq!(device.open_ids(), BTreeSet::from([tab(1), tab(2)]));
    }
}

#[test]
fn an_old_device_rename_reaches_loro_devices() {
    let folder = Folder::new();
    let (mut a, mut b, mut c) = two_moved_one_old(&folder, &[1]);
    c.rename(tab(1), "Renamed on the shipped release", 3_000);
    rounds(&mut [&mut c, &mut a, &mut b], 3_100);
    for device in [&a, &b] {
        assert_eq!(
            device.name_of(tab(1)).as_deref(),
            Some("Renamed on the shipped release")
        );
    }
}

#[test]
fn an_old_device_close_reaches_loro_devices() {
    let folder = Folder::new();
    let (mut a, mut b, mut c) = two_moved_one_old(&folder, &[1, 2]);
    // A tab born in Loro is in no file of the shipped release, and its
    // absence there closes nothing.
    a.open_tab(tab(3), WORKSPACE, 2_900);
    rounds(&mut [&mut a, &mut b], 2_950);
    c.close(tab(1));
    rounds(&mut [&mut c, &mut a, &mut b], 3_100);
    for device in [&a, &b] {
        assert_eq!(device.open_ids(), BTreeSet::from([tab(2), tab(3)]));
    }
    assert_eq!(c.open_ids(), BTreeSet::from([tab(2)]));
}

#[test]
fn an_old_device_edit_never_reopens_a_loro_close() {
    let folder = Folder::new();
    let (mut a, mut b, mut c) = two_moved_one_old(&folder, &[1, 2]);
    a.close(tab(1));
    rounds(&mut [&mut a, &mut b], 3_000);
    // The shipped release never reads a Loro file, so C keeps the tab and
    // goes on editing it.
    c.rename(tab(1), "Renamed on the shipped release", 4_000);
    c.move_to(tab(1), WORKSPACE, 4_001);
    for from in [5_000, 6_000] {
        rounds(&mut [&mut c, &mut a, &mut b], from);
    }
    for device in [&a, &b] {
        assert_eq!(device.open_ids(), BTreeSet::from([tab(2)]));
    }
    assert!(c.open_ids().contains(&tab(1)));

    // A device that joins after the close and the trims that followed.
    let mut d: Device = NewDevice::resume_moving(&folder, 4).into();
    for step in 0..4 {
        round(&mut d, 7_000 + 10 * step);
    }
    c.rename(tab(1), "Renamed again", 8_000);
    rounds(&mut [&mut c, &mut d, &mut a, &mut b], 8_100);
    for device in [&a, &b, &d] {
        assert_eq!(device.open_ids(), BTreeSet::from([tab(2)]));
    }
}

#[test]
fn a_rename_made_in_loro_holds_over_a_later_rename_on_the_shipped_release() {
    let folder = Folder::new();
    let (mut a, mut b, mut c) = two_moved_one_old(&folder, &[1]);
    a.rename(tab(1), "Renamed in Loro", 3_000);
    rounds(&mut [&mut a, &mut b], 3_100);
    c.rename(tab(1), "Renamed on the shipped release", 4_000);
    rounds(&mut [&mut c, &mut a, &mut b], 4_100);
    for device in [&a, &b] {
        assert_eq!(device.name_of(tab(1)).as_deref(), Some("Renamed in Loro"));
    }
}

#[test]
fn an_older_rename_on_the_shipped_release_loses_to_a_newer_one() {
    let folder = Folder::new();
    let (mut a, mut b, mut c) = two_moved_one_old(&folder, &[1]);
    let mut d: Device = OldDevice::new(&folder, 4).into();
    rounds(&mut [&mut d], 2_500);
    // Neither old device sees the other's file.
    folder.shared().hide_json_of(3);
    c.rename(tab(1), "Older", 3_000);
    rounds(&mut [&mut c], 3_000);
    d.rename(tab(1), "Newer", 3_500);
    rounds(&mut [&mut d, &mut a, &mut b], 3_600);
    folder.shared().reveal();
    folder.shared().hide_json_of(4);
    rounds(&mut [&mut a, &mut b], 4_000);
    folder.shared().reveal();
    for device in [&a, &b] {
        assert_eq!(device.name_of(tab(1)).as_deref(), Some("Newer"));
    }
}

#[test]
fn two_loro_devices_bridging_the_same_change_agree() {
    let folder = Folder::new();
    let (mut a, mut b, mut c) = two_moved_one_old(&folder, &[1]);
    c.rename(tab(1), "Renamed on the shipped release", 3_000);
    c.open_tab(tab(2), WORKSPACE, 3_001);
    round(&mut c, 3_010);
    // Each takes the change in before it sees the other's file.
    folder.shared().hide_loro_of(2);
    round(&mut a, 3_100);
    folder.shared().reveal();
    folder.shared().hide_loro_of(1);
    round(&mut b, 3_200);
    folder.shared().reveal();
    for from in [4_000, 5_000] {
        rounds(&mut [&mut a, &mut b, &mut c], from);
    }
    for device in [&a, &b] {
        assert_eq!(device.open_ids(), BTreeSet::from([tab(1), tab(2)]));
        assert_eq!(
            device.name_of(tab(1)).as_deref(),
            Some("Renamed on the shipped release")
        );
    }

    // Once both hold everything, passing again writes nothing.
    let files = (folder.shared().loro_of(1), folder.shared().loro_of(2));
    rounds(&mut [&mut a, &mut b, &mut c], 6_000);
    assert_eq!(
        (folder.shared().loro_of(1), folder.shared().loro_of(2)),
        files
    );
}

/// B adds a tab an old device opened and closes it in Loro while A, which
/// has not seen B's file, adds it too. A makes many changes first, so its
/// add outranks the close in Loro's order.
#[test]
fn a_tab_closed_in_loro_stays_closed_when_another_device_adds_it_unseen() {
    let folder = Folder::new();
    let (mut a, mut b, mut c) = two_moved_one_old(&folder, &[1]);
    c.open_tab(tab(2), WORKSPACE, 3_000);
    round(&mut c, 3_010);
    folder.shared().hide_loro_of(1);
    round(&mut b, 3_100);
    assert!(b.open_ids().contains(&tab(2)));
    b.close(tab(2));
    round(&mut b, 3_200);
    folder.shared().reveal();
    folder.shared().hide_loro_of(2);
    for n in 10..60 {
        a.open_tab(tab(n), WORKSPACE, 3_250 + n as u64);
    }
    round(&mut a, 3_300);
    assert!(a.open_ids().contains(&tab(2)));
    folder.shared().reveal();
    for from in [4_000, 5_000] {
        rounds(&mut [&mut a, &mut b, &mut c], from);
    }
    for device in [&a, &b] {
        assert!(!device.open_ids().contains(&tab(2)), "the close holds");
        assert!(device.open_ids().contains(&tab(1)));
    }
}

/// B closes a tab on the shipped release before it moves, while C, offline,
/// still holds it. C's file must not bring it back.
#[test]
fn a_close_made_before_moving_holds_against_an_offline_old_device() {
    let folder = Folder::new();
    let mut a: Device = OldDevice::new(&folder, 1).into();
    let mut b: Device = OldDevice::new(&folder, 2).into();
    let mut c: Device = OldDevice::new(&folder, 3).into();
    a.open_tab(tab(1), WORKSPACE, 10);
    rounds(&mut [&mut a, &mut b, &mut c], 100);
    move_to_loro(&mut a, 500);
    c.open_tab(tab(2), WORKSPACE, 1_000);
    rounds(&mut [&mut c, &mut b], 1_100);
    assert!(b.open_ids().contains(&tab(2)));
    // C goes offline. B closes the tab, then moves, and its `.json` file
    // becomes a stub before C or A reads it, so only the view B's document
    // records knows of the close.
    b.close(tab(2));
    rounds(&mut [&mut b], 2_000);
    move_to_loro(&mut b, 3_000);
    assert!(folder.shared().json_is_stub_of(2));
    assert_eq!(b.open_ids(), BTreeSet::from([tab(1)]), "C's file is read");
    rounds(&mut [&mut a, &mut b], 3_500);
    // C comes back, still holding the tab.
    rounds(&mut [&mut c], 4_000);
    assert!(c.open_ids().contains(&tab(2)));
    // The tab never shows on a moved device, not even for one pass.
    for step in 0..6 {
        for (i, device) in [&mut a, &mut b, &mut c].into_iter().enumerate() {
            round(device, 5_000 + 10 * (step * 4 + i as u64));
        }
        for device in [&a, &b] {
            assert_eq!(device.open_ids(), BTreeSet::from([tab(1)]), "{step}");
        }
    }
}

#[test]
fn old_devices_keep_syncing_each_other_and_see_the_newer_device() {
    let folder = Folder::new();
    let mut a: Device = OldDevice::new(&folder, 1).into();
    let mut c: Device = OldDevice::new(&folder, 3).into();
    let mut d: Device = OldDevice::new(&folder, 4).into();
    a.open_tab(tab(1), WORKSPACE, 10);
    rounds(&mut [&mut a, &mut c, &mut d], 100);
    move_to_loro(&mut a, 1_000);
    rounds(&mut [&mut a], 1_500);
    assert!(folder.shared().json_is_stub_of(1));
    assert!(folder.shared().has_premigration_of(1));

    c.open_tab(tab(2), WORKSPACE, 2_000);
    rounds(&mut [&mut c, &mut d, &mut a], 2_100);
    d.rename(tab(2), "Renamed on D", 3_000);
    d.close(tab(1));
    rounds(&mut [&mut d, &mut c, &mut a], 3_100);
    for device in [&c, &d, &a] {
        assert_eq!(device.open_ids(), BTreeSet::from([tab(2)]));
        assert_eq!(device.name_of(tab(2)).as_deref(), Some("Renamed on D"));
    }
    for device in [&mut c, &mut d] {
        let report = device.sync_shared(4_000);
        assert_eq!(report.errors, 0, "{report:?}");
        assert_eq!(report.schema_too_new, 1, "A's file is from a newer build");
    }
}

/// C, on the shipped release, opens a tab and closes it again, passing only
/// over the folder from its first pass on, so no pass of C's reads back a
/// file of its own that holds the tab. The tab closes on the device in
/// Loro, which took it in.
#[test]
fn a_tab_an_old_device_opened_and_closed_alone_closes_in_loro() {
    let folder = Folder::new();
    let mut a: Device = OldDevice::new(&folder, 1).into();
    let mut c: Device = OldDevice::new(&folder, 3).into();
    round(&mut a, 10);
    c.sync_profile(20);
    move_to_loro(&mut a, 100);
    c.open_tab(tab(1), WORKSPACE, 1_000);
    c.open_tab(tab(2), WORKSPACE, 1_001);
    c.sync_shared(1_002);
    rounds(&mut [&mut a], 1_100);
    assert!(a.open_ids().contains(&tab(1)));
    c.close(tab(1));
    c.sync_shared(2_000);
    rounds(&mut [&mut a], 2_100);
    assert_eq!(a.open_ids(), BTreeSet::from([tab(2)]));
}

/// A device in Loro whose clock is years slow takes in an old device's
/// close as one with a right clock does: no clock reading of a device in
/// Loro decides what the bridge does.
#[test]
fn a_loro_device_years_slow_takes_an_old_device_close() {
    const YEARS: u64 = 3 * 365 * 24 * 60 * 60 * 1000;
    let real = 1_800_000_000_000;
    let folder = Folder::new();
    let mut a: Device = OldDevice::new(&folder, 1).into();
    let mut c: Device = OldDevice::new(&folder, 3).into();
    round(&mut a, real - YEARS);
    round(&mut c, real);
    a.update_to_loro();
    for step in 0..4 {
        round(&mut a, real - YEARS + 100 + 10 * step);
    }
    c.open_tab(tab(1), WORKSPACE, real + 1_000);
    c.open_tab(tab(2), WORKSPACE, real + 1_001);
    round(&mut c, real + 1_100);
    round(&mut a, real - YEARS + 1_200);
    assert!(a.open_ids().contains(&tab(1)));
    c.close(tab(1));
    round(&mut c, real + 2_000);
    round(&mut a, real - YEARS + 2_100);
    assert_eq!(a.open_ids(), BTreeSet::from([tab(2)]));
}
