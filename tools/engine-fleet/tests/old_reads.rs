// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! The shipped engine reading the files a device that has moved to Loro
//! leaves in the folder.

use std::collections::BTreeSet;

use fleet::{Device, Folder, NewDevice, OldDevice, Uuid, WORKSPACE};

fn tab(n: u128) -> Uuid {
    Uuid::from_u128(0x100 + n)
}

#[test]
fn rc14_skips_a_stub_as_newer_and_syncs_the_rest() {
    let folder = Folder::new();
    let mut first: Device = OldDevice::new(&folder, 1).into();
    let mut second: Device = OldDevice::new(&folder, 2).into();
    let mut mover: Device = NewDevice::new(&folder, 3).into();

    mover.open_tab(tab(3), WORKSPACE, 10);
    for now in [20, 30] {
        mover.sync_shared(now);
        first.sync_shared(now);
        second.sync_shared(now);
    }
    assert_eq!(first.open_ids(), BTreeSet::from([tab(3)]));

    folder.shared().leave_for_loro(3);

    first.open_tab(tab(1), WORKSPACE, 40);
    second.open_tab(tab(2), WORKSPACE, 41);
    let mut reports = Vec::new();
    for now in [50, 60, 70] {
        reports.push(first.sync_shared(now));
        reports.push(second.sync_shared(now));
    }

    for report in &reports {
        assert_eq!(report.schema_too_new, 1, "the stub is a newer file");
        assert_eq!(report.errors, 0);
        assert!(!report.refused_write);
    }
    let all = BTreeSet::from([tab(1), tab(2), tab(3)]);
    assert_eq!(first.open_ids(), all);
    assert_eq!(second.open_ids(), all);
}

#[test]
fn rc14_never_lists_a_loro_or_premigration_file() {
    let with_files = Folder::new();
    let control = Folder::new();
    let mut device: Device = OldDevice::new(&with_files, 1).into();
    let mut alone: Device = OldDevice::new(&control, 1).into();
    let mut mover: Device = NewDevice::new(&with_files, 3).into();
    mover.open_tab(tab(3), WORKSPACE, 10);
    mover.sync_shared(20);

    let store = with_files.shared();
    store.leave_for_loro(3);
    let json: Vec<String> = store
        .paths()
        .into_iter()
        .filter(|path| path.ends_with(".json"))
        .collect();
    assert_eq!(json.len(), 1, "the stub is the one .json file left");
    let others: Vec<String> = store
        .paths()
        .into_iter()
        .filter(|path| path.ends_with(".loro") || path.ends_with(".premigration"))
        .collect();
    assert_eq!(others.len(), 2);

    let report = device.sync_shared(30);
    let baseline = alone.sync_shared(30);

    // Every file the mover left is in format 2, so an engine that listed the
    // `.loro` or `.premigration` file would count three newer files, not one.
    assert_eq!(report.schema_too_new, 1);
    assert_eq!(report.errors, baseline.errors);
    assert_eq!(report.merged, baseline.merged);
}

/// A device born in Loro leaves the stub at its `.json` path, as a device
/// that moved does, so the shipped release reports a file from a newer
/// build and goes on syncing the rest.
#[test]
fn rc14_reports_a_device_born_in_loro_as_newer() {
    let folder = Folder::new();
    let mut old: Device = OldDevice::new(&folder, 1).into();
    old.open_tab(tab(1), WORKSPACE, 10);
    old.sync_profile(11);
    old.sync_shared(12);
    let mut born: Device = NewDevice::resume_moving(&folder, 2).into();
    for now in [20, 30, 40] {
        born.sync_profile(now);
        born.sync_shared(now + 1);
        born.sync_profile(now + 2);
    }
    assert!(folder.shared().json_is_stub_of(2), "the stub is out");

    old.open_tab(tab(2), WORKSPACE, 50);
    let report = old.sync_shared(51);
    assert_eq!(report.schema_too_new, 1, "the born device's file is newer");
    assert_eq!(report.errors, 0);
    assert!(!report.refused_write);
    assert_eq!(old.open_ids(), BTreeSet::from([tab(1), tab(2)]));
}
