// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! This device's private record of when it saw each node change, in
//! timer time: what the timers that move or delete data read in place of
//! a synced stamp (spec §5.3). Timer time is the host's own corrected
//! clock, which it gives only once it has checked that clock in this
//! session. A synced stamp is a label another device's clock may have
//! written wrong; the record holds only times this device read itself, so
//! no other device's clock can make a timer act early.
//!
//! The record lives in this device's profile and is never synced. A node
//! another device changed is recorded when this device first sees the
//! change, so a late arrival only delays a timer.

use std::collections::BTreeMap;

use serde::{Deserialize, Serialize};

use crate::types::{Document, NodeId, NodeKind, Timestamp};

/// When this device saw one node change, and what it saw.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
pub struct Seen {
    /// Timer time when the change was seen.
    pub at: Timestamp,
    /// `signature` of the node then.
    pub sig: u64,
    /// When the host last said this device looked at the node, as the host
    /// wrote it (its `lastActive`): compared for equality only, so a new
    /// look counts as a change seen now, whatever its clock said.
    #[serde(default, skip_serializing_if = "is_zero")]
    pub active: Timestamp,
}

fn is_zero(at: &Timestamp) -> bool {
    *at == 0
}

/// The record for one document, by node id.
pub type Record = BTreeMap<NodeId, Seen>;

/// What a timer counts as a change to `node`: for a tab, group, split or
/// workspace, a touch, an open or a move; for an Archive entry, the entry
/// itself, which is written once. Each stamp is compared for equality only,
/// so a wrong clock makes no change look older or newer.
fn signature(node: &crate::types::Node) -> u64 {
    let parts: [(Option<crate::store::DeviceId>, Timestamp); 2] = match node.kind {
        NodeKind::Archived => [(node.content_by, node.content_at), (None, 0)],
        _ => [
            (node.touched_by, node.touched_at),
            (node.placement_by, node.placement_at),
        ],
    };
    // FNV-1a: stable across builds and platforms, unlike `DefaultHasher`.
    let mut hash: u64 = 0xcbf2_9ce4_8422_2325;
    for (by, at) in parts {
        let by = by.map_or([0; 16], |by| *by.as_bytes());
        for byte in by.iter().chain(at.to_be_bytes().iter()) {
            hash ^= u64::from(*byte);
            hash = hash.wrapping_mul(0x0100_0000_01b3);
        }
    }
    hash
}

/// Drops from `record` every node `doc` no longer holds, and says whether
/// it dropped any. It needs no time, so a closed node leaves the record at
/// once, timer time or not: the record keeps nothing the user deleted.
pub fn drop_gone(doc: &Document, record: &mut Record) -> bool {
    let before = record.len();
    record.retain(|id, _| doc.nodes.contains_key(id));
    record.len() != before
}

/// Brings `record` up to `doc` at timer time `at`: a node it
/// lacks, or whose `signature` differs, is recorded as seen now, and a
/// node `doc` no longer holds is dropped. With `active`, the host's
/// `lastActive` for each node, a node whose value there differs from the
/// one recorded is seen now too. Says whether anything changed.
pub fn note_changes(
    doc: &Document,
    record: &mut Record,
    at: Timestamp,
    active: Option<&BTreeMap<NodeId, Timestamp>>,
) -> bool {
    let mut changed = drop_gone(doc, record);
    for (id, node) in &doc.nodes {
        let sig = signature(node);
        let looked = active.map(|active| active.get(id).copied().unwrap_or(0));
        match record.get_mut(id) {
            Some(seen) if seen.sig == sig && looked.is_none_or(|a| a == seen.active) => {}
            Some(seen) => {
                *seen = Seen {
                    at,
                    sig,
                    active: looked.unwrap_or(seen.active),
                };
                changed = true;
            }
            None => {
                record.insert(
                    *id,
                    Seen {
                        at,
                        sig,
                        active: looked.unwrap_or(0),
                    },
                );
                changed = true;
            }
        }
    }
    changed
}

/// The record's times alone, as [`crate::archive::Sweep::seen`] and
/// [`crate::archive::expire_seen`] take them.
pub fn seen_at(record: &Record) -> BTreeMap<NodeId, Timestamp> {
    record.iter().map(|(id, seen)| (*id, seen.at)).collect()
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::types::test_support::{dev_a, dev_b, uid};

    #[test]
    fn a_change_is_recorded_when_seen_and_labels_never_decide() {
        let mut doc = Document::new();
        doc.add_workspace("W", None, uid(1), dev_a(), 1);
        // A label forty years ahead, as a wrong clock writes it.
        let ahead = 40 * 365 * 24 * 3_600_000;
        doc.add_tab(uid(1), "T", "https://t.example/", uid(2), dev_a(), ahead);
        let mut record = Record::new();
        assert!(note_changes(&doc, &mut record, 500, None));
        assert_eq!(record[&uid(2)].at, 500, "seen at timer time");

        assert!(
            !note_changes(&doc, &mut record, 900, None),
            "nothing changed"
        );
        assert_eq!(record[&uid(2)].at, 500);

        doc.touch(uid(2), dev_b(), 3);
        assert!(note_changes(&doc, &mut record, 900, None));
        assert_eq!(
            record[&uid(2)].at,
            900,
            "a touch from the past is still seen now"
        );

        doc.rename(uid(2), "Renamed", dev_a(), 4);
        assert!(
            !note_changes(&doc, &mut record, 950, None),
            "a rename is no use"
        );

        doc.remove(uid(2));
        assert!(note_changes(&doc, &mut record, 1000, None));
        assert!(!record.contains_key(&uid(2)), "a closed node is forgotten");
    }

    #[test]
    fn a_new_look_is_a_change_seen_now() {
        let mut doc = Document::new();
        doc.add_workspace("W", None, uid(1), dev_a(), 1);
        let mut record = Record::new();
        let mut active = BTreeMap::from([(uid(1), 5)]);
        note_changes(&doc, &mut record, 100, Some(&active));
        assert!(!note_changes(&doc, &mut record, 200, Some(&active)));
        assert!(
            !note_changes(&doc, &mut record, 200, None),
            "no looks given"
        );
        // A look the host stamped earlier than the last is still a new one.
        active.insert(uid(1), 3);
        assert!(note_changes(&doc, &mut record, 300, Some(&active)));
        assert_eq!(record[&uid(1)].at, 300);
    }

    #[test]
    fn a_closed_node_leaves_the_record_with_no_time() {
        let mut doc = Document::new();
        doc.add_workspace("W", None, uid(1), dev_a(), 1);
        doc.add_tab(uid(1), "T", "https://t.example/", uid(2), dev_a(), 2);
        let mut record = Record::new();
        note_changes(&doc, &mut record, 500, None);
        assert!(!drop_gone(&doc, &mut record), "nothing closed");
        assert_eq!(record.len(), 2);

        doc.remove(uid(2));
        assert!(drop_gone(&doc, &mut record));
        assert_eq!(record.keys().copied().collect::<Vec<_>>(), vec![uid(1)]);
        assert_eq!(record[&uid(1)].at, 500, "what stays keeps its time");
    }

    #[test]
    fn the_record_round_trips_as_json() {
        let mut doc = Document::new();
        doc.add_workspace("W", None, uid(1), dev_a(), 1);
        let mut record = Record::new();
        note_changes(&doc, &mut record, 7, None);
        let json = serde_json::to_string(&record).unwrap();
        let back: Record = serde_json::from_str(&json).unwrap();
        assert_eq!(back, record);
    }
}
