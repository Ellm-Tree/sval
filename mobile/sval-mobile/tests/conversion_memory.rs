// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! The memory a list's conversion takes, counted by this test's allocator.
//! iOS ends an app that takes too much, and the malware lists run to tens of
//! megabytes. The file holds one test, since the count is the process's.

use std::alloc::{GlobalAlloc, Layout, System};
use std::sync::atomic::{AtomicUsize, Ordering::Relaxed};

static LIVE: AtomicUsize = AtomicUsize::new(0);
static PEAK: AtomicUsize = AtomicUsize::new(0);

struct Counting;

unsafe impl GlobalAlloc for Counting {
    unsafe fn alloc(&self, layout: Layout) -> *mut u8 {
        let live = LIVE.fetch_add(layout.size(), Relaxed) + layout.size();
        PEAK.fetch_max(live, Relaxed);
        unsafe { System.alloc(layout) }
    }

    unsafe fn dealloc(&self, memory: *mut u8, layout: Layout) {
        LIVE.fetch_sub(layout.size(), Relaxed);
        unsafe { System.dealloc(memory, layout) }
    }
}

#[global_allocator]
static ALLOCATOR: Counting = Counting;

#[test]
fn converting_a_large_list_takes_a_few_times_its_size() {
    let list: String = (0..60_000)
        .map(|n| {
            format!("||host{n}.example/releases/download/{n}/a-file-named-like-malware.zip^$all\n")
        })
        .collect();
    let size = list.len();
    let before = LIVE.load(Relaxed);
    PEAK.store(before, Relaxed);
    let converter = sval_mobile::blocking::RuleConverter::new(vec![list], true, vec![]);
    let mut rules = 0;
    while let Some(list) = converter.next_list() {
        rules += list.rules;
    }
    let taken = PEAK.load(Relaxed) - before;
    assert!(rules >= 60_000);
    // The JSON alone is about twice the list, and its buffer doubles as it
    // grows. Every rule held at once takes over thirty times the list.
    assert!(
        taken < size * 10,
        "converting {size} bytes took {taken}, {} times as much",
        taken / size
    );
}
