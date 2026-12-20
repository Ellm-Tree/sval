// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

use std::collections::BTreeSet;

use fleet::{Device, Folder, NewDevice, OldDevice, Uuid, WORKSPACE};

fn tab(n: u128) -> Uuid {
    Uuid::from_u128(0x100 + n)
}

#[test]
fn an_old_and_a_new_device_share_a_folder() {
    let folder = Folder::new();
    let mut old: Device = OldDevice::new(&folder, 1).into();
    let mut new: Device = NewDevice::new(&folder, 2).into();

    old.open_tab(tab(1), WORKSPACE, 10);
    new.open_tab(tab(2), WORKSPACE, 11);
    assert_eq!(old.open_ids(), BTreeSet::from([tab(1)]));
    assert_eq!(new.open_ids(), BTreeSet::from([tab(2)]));
    for now in [20, 30] {
        old.sync_shared(now);
        new.sync_shared(now);
    }

    let both = BTreeSet::from([tab(1), tab(2)]);
    assert_eq!(old.open_ids(), both);
    assert_eq!(new.open_ids(), both);
}

#[test]
fn an_updated_device_keeps_its_tabs_and_its_peers_keep_them() {
    let folder = Folder::new();
    let mut updated: Device = OldDevice::new(&folder, 1).into();
    let mut peer: Device = OldDevice::new(&folder, 2).into();

    updated.open_tab(tab(1), WORKSPACE, 10);
    updated.sync_profile(11);
    updated.update();
    assert!(matches!(updated, Device::New(_)));
    assert!(updated.open_ids().is_empty(), "the new engine starts empty");

    updated.sync_profile(20);
    assert_eq!(updated.open_ids(), BTreeSet::from([tab(1)]));

    updated.sync_shared(21);
    peer.sync_shared(22);
    assert_eq!(peer.open_ids(), BTreeSet::from([tab(1)]));
}

#[test]
fn a_close_reaches_a_device_on_the_other_engine() {
    let folder = Folder::new();
    let mut old: Device = OldDevice::new(&folder, 1).into();
    let mut new: Device = NewDevice::new(&folder, 2).into();

    old.open_tab(tab(1), WORKSPACE, 10);
    for now in [20, 30] {
        old.sync_shared(now);
        new.sync_shared(now);
    }
    assert_eq!(new.open_ids(), BTreeSet::from([tab(1)]));

    new.close(tab(1));
    for now in [40, 50] {
        new.sync_shared(now);
        old.sync_shared(now);
    }
    assert!(old.open_ids().is_empty());
    assert!(new.open_ids().is_empty());
}

/// Both devices pass over the shared folder until each has read the other's
/// latest file.
fn settle(a: &mut Device, b: &mut Device, from: u64) {
    for now in [from, from + 1, from + 2] {
        a.sync_shared(now);
        b.sync_shared(now);
    }
}

fn pairs() -> [(Device, Device); 2] {
    let old_first = Folder::new();
    let new_first = Folder::new();
    [
        (
            OldDevice::new(&old_first, 1).into(),
            NewDevice::new(&old_first, 2).into(),
        ),
        (
            NewDevice::new(&new_first, 1).into(),
            OldDevice::new(&new_first, 2).into(),
        ),
    ]
}

#[test]
fn a_local_tab_stays_on_its_device_whichever_engine_either_runs() {
    for (mut owner, mut peer) in pairs() {
        owner.open_local_tab(tab(1), WORKSPACE, 10);
        owner.open_tab(tab(2), WORKSPACE, 11);
        assert_eq!(owner.local_ids(), BTreeSet::from([tab(1)]));

        settle(&mut owner, &mut peer, 20);

        assert_eq!(peer.open_ids(), BTreeSet::from([tab(2)]));
        assert!(peer.local_ids().is_empty());
        assert_eq!(owner.open_ids(), BTreeSet::from([tab(1), tab(2)]));
        assert_eq!(owner.local_ids(), BTreeSet::from([tab(1)]));
    }
}

#[test]
fn a_local_tab_survives_an_update() {
    let folder = Folder::new();
    let mut device: Device = OldDevice::new(&folder, 1).into();
    device.open_local_tab(tab(1), WORKSPACE, 10);
    device.sync_profile(11);
    device.sync_shared(12);

    device.update();
    device.sync_profile(20);
    device.sync_shared(21);

    assert_eq!(device.local_ids(), BTreeSet::from([tab(1)]));
}

#[test]
fn a_rename_and_a_move_reach_a_device_on_the_other_engine() {
    for (mut editor, mut reader) in pairs() {
        let group = Uuid::from_u128(0x200);
        editor.open_group(group, 9);
        editor.open_tab(tab(1), WORKSPACE, 10);
        settle(&mut editor, &mut reader, 20);
        assert_eq!(reader.name_of(tab(1)).as_deref(), Some("Tab"));
        assert_eq!(reader.parent_of(tab(1)), Some(WORKSPACE));

        editor.rename(tab(1), "Renamed", 30);
        editor.move_to(tab(1), group, 31);
        settle(&mut editor, &mut reader, 40);

        assert_eq!(reader.name_of(tab(1)).as_deref(), Some("Renamed"));
        assert_eq!(reader.parent_of(tab(1)), Some(group));
        assert_eq!(reader.name_of(Uuid::from_u128(0x999)), None);
    }
}

/// A device whose clock ran years ahead renames a tab, and another device
/// renames it later by its own clock.
fn a_fast_clock_renames_then_another_device_does(
    fast: &mut Device,
    other: &mut Device,
    clamp: bool,
) {
    const YEARS_AHEAD: u64 = 3 * 365 * 24 * 60 * 60 * 1000;
    fast.open_tab(tab(1), WORKSPACE, 10);
    settle(fast, other, 20);

    fast.rename(tab(1), "fast", YEARS_AHEAD);
    if clamp {
        fast.sync_profile_clamped(100, 100);
    } else {
        fast.sync_profile(100);
    }
    fast.sync_shared(101);
    other.rename(tab(1), "other", 500);
    settle(fast, other, 600);
}

#[test]
fn a_clock_years_ahead_wins_a_rename_without_the_first_reading_clamp() {
    for (mut fast, mut other) in pairs() {
        a_fast_clock_renames_then_another_device_does(&mut fast, &mut other, false);
        assert_eq!(fast.name_of(tab(1)).as_deref(), Some("fast"));
        assert_eq!(other.name_of(tab(1)).as_deref(), Some("fast"));
    }
}

#[test]
fn the_first_reading_clamp_returns_a_fast_clocks_stamps_to_the_reading() {
    for (mut fast, mut other) in pairs() {
        a_fast_clock_renames_then_another_device_does(&mut fast, &mut other, true);
        assert_eq!(fast.name_of(tab(1)).as_deref(), Some("other"));
        assert_eq!(other.name_of(tab(1)).as_deref(), Some("other"));
    }
}
