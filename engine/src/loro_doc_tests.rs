// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! A document's nodes held in Loro: the mapping each way, and how local edits
//! merge with a peer's.

use std::collections::BTreeMap;

use loro::{ExportMode, LoroDoc};

use crate::loro_doc::{apply_local, is_closed, node_meta, seed, to_document};
use crate::types::test_support::{base_doc, dev_a, dev_b, generate_peers, uid, ws_of};
use crate::types::{AgentMark, DeviceMark, Document, Source};

fn loro(peer: u64) -> LoroDoc {
    let doc = LoroDoc::new();
    doc.set_peer_id(peer).unwrap();
    doc
}

/// Each side imports everything the other holds.
fn exchange(a: &LoroDoc, b: &LoroDoc) {
    let from_a = a.export(ExportMode::all_updates()).unwrap();
    let from_b = b.export(ExportMode::all_updates()).unwrap();
    a.import(&from_b).unwrap();
    b.import(&from_a).unwrap();
}

/// A document with a workspace and two tabs in it, seeded into peer 1, and a
/// second peer holding the same.
fn two_peers() -> (Document, LoroDoc, LoroDoc) {
    let mut doc = base_doc();
    let ws = ws_of(&doc);
    doc.add_tab(ws, "one", "https://one.example/", uid(10), dev_a(), 5);
    doc.add_tab(ws, "two", "https://two.example/", uid(11), dev_a(), 5);
    let (a, b) = (loro(1), loro(2));
    seed(&a, &doc).unwrap();
    exchange(&a, &b);
    (doc, a, b)
}

/// Gives the nodes of `doc` every optional part a node can carry, so a round
/// trip covers each Loro key.
fn decorate(doc: &mut Document, seed: u64) {
    let ids: Vec<_> = doc.nodes.keys().copied().collect();
    let pick = |n: u64| ids[((seed.wrapping_mul(31).wrapping_add(n)) % ids.len() as u64) as usize];
    doc.node_mut(pick(1)).unwrap().source = Some(Source {
        at: seed + 3,
        by: dev_b(),
        service: "rss".into(),
        host: "feed.example".into(),
        query: format!("q{seed}"),
        every_minutes: 30,
        hide_read: seed.is_multiple_of(2),
        extra: BTreeMap::from([("future".into(), serde_json::json!([1, "x"]))]),
    });
    let touched = doc.node_mut(pick(2)).unwrap();
    touched.touched_at = seed + 9;
    touched.touched_by = (!seed.is_multiple_of(3)).then(dev_a);
    doc.node_mut(pick(3)).unwrap().agent = Some(AgentMark {
        label: "Agent".into(),
        device: dev_a(),
    });
    doc.node_mut(pick(4)).unwrap().device_home = Some(DeviceMark { device: dev_b() });
    doc.node_mut(pick(5)).unwrap().extra.insert(
        "unknown_group".into(),
        serde_json::json!({ "k": seed, "f": 1.5 }),
    );
    doc.node_mut(pick(6))
        .unwrap()
        .content
        .extra
        .insert("future".into(), serde_json::json!({ "in_group": seed }));
    doc.extra
        .insert("doc_level".into(), serde_json::json!({ "seed": seed }));
}

proptest::proptest! {
    /// Whatever a document holds, seeding it into Loro and reading it back
    /// gives the same nodes and document-level fields.
    #[test]
    fn round_trips_any_document(seed_value in 0u64..300) {
        for mut doc in generate_peers(seed_value, 3) {
            decorate(&mut doc, seed_value);
            let held = loro(7);
            seed(&held, &doc).unwrap();
            let back = to_document(&held).unwrap();
            proptest::prop_assert_eq!(&back.nodes, &doc.nodes);
            proptest::prop_assert_eq!(&back.extra, &doc.extra);
        }
    }
}

#[test]
fn a_document_read_back_carries_only_shared_state() {
    let (_, a, _) = two_peers();
    let back = to_document(&a).unwrap();
    let fresh = Document::new();
    assert_eq!(back.schema.major, fresh.schema.major);
    assert_eq!(back.schema.minor, fresh.schema.minor);
    assert_eq!(back.written_at, 0);
    assert_eq!(back.written_by, None);
    assert!(back.seen.is_empty());
}

#[test]
fn seed_records_old_stamps_and_never_marks_a_node_native() {
    let (doc, a, _) = two_peers();
    let meta = node_meta(&a, uid(10))
        .unwrap()
        .expect("a seeded node has its meta");
    assert!(!meta.native);
    assert_eq!(meta.legacy["content"], (Some(dev_a()), 5));
    assert_eq!(meta.legacy["placement"], (Some(dev_a()), 5));
    assert!(!meta.legacy.contains_key("source"));
    assert!(!meta.legacy.contains_key("touched"));

    // Seed 3 leaves the touch stamp unattributed, and seed 4 attributes it.
    for value in [3, 4] {
        let mut fed = doc.clone();
        decorate(&mut fed, value);
        let held = loro(9);
        seed(&held, &fed).unwrap();
        for (id, node) in &fed.nodes {
            let legacy = node_meta(&held, *id).unwrap().unwrap().legacy;
            if let Some(source) = &node.source {
                assert_eq!(legacy["source"], (Some(source.by), source.at));
            }
            if node.touched_at != 0 {
                assert_eq!(legacy["touched"], (node.touched_by, node.touched_at));
            }
        }
        assert!(node_meta(&held, uid(999)).unwrap().is_none());
    }
}

#[test]
fn a_local_close_is_a_delete() {
    let (base, a, _) = two_peers();
    let mut current = base.clone();
    current.remove(uid(10));

    apply_local(&a, Some(&base), &current).unwrap();

    let back = to_document(&a).unwrap();
    assert!(!back.nodes.contains_key(&uid(10)));
    assert!(back.nodes.contains_key(&uid(11)));
    assert!(is_closed(&a, uid(10)));
    assert!(!is_closed(&a, uid(11)), "a live node is not closed");
    assert!(!is_closed(&a, uid(999)), "a node never held is not closed");
}

#[test]
fn without_a_base_nothing_is_deleted_and_held_nodes_are_left_alone() {
    let (base, a, _) = two_peers();
    let mut current = base.clone();
    current.remove(uid(10));
    current.rename(uid(11), "renamed", dev_b(), 20);
    let ws = ws_of(&current);
    current.add_tab(ws, "new", "https://new.example/", uid(12), dev_b(), 20);

    apply_local(&a, None, &current).unwrap();

    let back = to_document(&a).unwrap();
    assert!(back.nodes.contains_key(&uid(10)), "no base, so no delete");
    assert_eq!(back.nodes[&uid(11)], base.nodes[&uid(11)]);
    assert_eq!(back.nodes[&uid(12)], current.nodes[&uid(12)]);
    assert!(node_meta(&a, uid(12)).unwrap().unwrap().native);
    assert!(!node_meta(&a, uid(11)).unwrap().unwrap().native);
}

#[test]
fn a_local_edit_sets_only_its_group() {
    let (base, _, b) = two_peers();
    let mut current = base.clone();
    current.rename(uid(10), "renamed", dev_b(), 20);

    apply_local(&b, Some(&base), &current).unwrap();

    let nodes = b.get_map("nodes");
    let node = match nodes.get(&uid(10).to_string()) {
        Some(loro::ValueOrContainer::Container(loro::Container::Map(m))) => m,
        other => panic!("the node must be a map, got {other:?}"),
    };
    assert_eq!(node.get_last_editor("content"), Some(2));
    for key in ["kind", "placement", "lifecycle", "appearance"] {
        assert_eq!(
            node.get_last_editor(key),
            Some(1),
            "{key} must keep the seed's write"
        );
    }
    assert!(node_meta(&b, uid(10)).unwrap().unwrap().native);
    assert!(
        !node_meta(&b, uid(11)).unwrap().unwrap().native,
        "an unedited node is untouched"
    );
    assert_eq!(to_document(&b).unwrap().nodes, current.nodes);
}

#[test]
fn a_peer_change_since_the_base_survives_a_local_edit() {
    let (base, a, b) = two_peers();

    let mut renamed = base.clone();
    renamed.rename(uid(10), "renamed on B", dev_b(), 20);
    apply_local(&b, Some(&base), &renamed).unwrap();
    exchange(&a, &b);

    // A edits from the base it last handed out, from before the rename.
    let mut moved = base.clone();
    let ws = ws_of(&moved);
    crate::tree::move_node(&mut moved, uid(10), ws, Some(uid(11)), None, dev_a(), 21).unwrap();
    apply_local(&a, Some(&base), &moved).unwrap();
    exchange(&a, &b);

    for side in [&a, &b] {
        let node = &to_document(side).unwrap().nodes[&uid(10)];
        assert_eq!(node.content.name, "renamed on B");
        assert_eq!(node.placement, moved.nodes[&uid(10)].placement);
    }
}

#[test]
fn a_close_beats_a_concurrent_edit() {
    let (base, a, b) = two_peers();

    let mut closed = base.clone();
    closed.remove(uid(10));
    apply_local(&a, Some(&base), &closed).unwrap();

    let mut edited = base.clone();
    edited.rename(uid(10), "edited on B", dev_b(), 30);
    apply_local(&b, Some(&base), &edited).unwrap();

    exchange(&a, &b);
    for side in [&a, &b] {
        assert!(!to_document(side).unwrap().nodes.contains_key(&uid(10)));
        assert!(is_closed(side, uid(10)));
    }

    // B's next local edit, from a base that still had the tab, must not
    // bring it back.
    let mut again = edited.clone();
    again.rename(uid(10), "edited again", dev_b(), 31);
    apply_local(&b, Some(&edited), &again).unwrap();
    assert!(!to_document(&b).unwrap().nodes.contains_key(&uid(10)));
}

#[test]
fn the_same_uuid_on_two_devices_is_one_node() {
    let (a, b) = (loro(1), loro(2));
    let empty = Document::new();

    let mut on_a = empty.clone();
    on_a.add_tab(uid(1), "from A", "https://x.example/", uid(50), dev_a(), 5);
    apply_local(&a, Some(&empty), &on_a).unwrap();

    let mut on_b = empty.clone();
    on_b.add_tab(uid(1), "from B", "https://x.example/", uid(50), dev_b(), 6);
    on_b.node_mut(uid(50)).unwrap().agent = Some(AgentMark {
        label: "Agent".into(),
        device: dev_b(),
    });
    apply_local(&b, Some(&empty), &on_b).unwrap();

    exchange(&a, &b);
    let (from_a, from_b) = (to_document(&a).unwrap(), to_document(&b).unwrap());
    assert_eq!(from_a.nodes, from_b.nodes);
    assert_eq!(from_a.nodes.len(), 1);
    assert_eq!(
        from_a.nodes[&uid(50)].agent.as_ref().map(|m| m.device),
        Some(dev_b()),
        "a key only one side wrote is kept"
    );
}

#[test]
fn document_fields_follow_the_same_rules() {
    let (base, a, _) = two_peers();
    let mut current = base.clone();
    current.extra.insert("kept".into(), serde_json::json!(1));
    current.extra.insert("dropped".into(), serde_json::json!(2));
    apply_local(&a, Some(&base), &current).unwrap();

    let mut next = current.clone();
    next.extra.remove("dropped");
    next.extra
        .insert("kept".into(), serde_json::json!("changed"));
    apply_local(&a, Some(&current), &next).unwrap();
    assert_eq!(to_document(&a).unwrap().extra, next.extra);

    // Without a base, a field Loro already holds is left as it is.
    let mut other = base.clone();
    other
        .extra
        .insert("kept".into(), serde_json::json!("other"));
    other.extra.insert("added".into(), serde_json::json!(true));
    apply_local(&a, None, &other).unwrap();
    let extra = to_document(&a).unwrap().extra;
    assert_eq!(extra["kept"], serde_json::json!("changed"));
    assert_eq!(extra["added"], serde_json::json!(true));
}

#[test]
fn a_group_that_goes_away_is_removed() {
    let (mut base, _, _) = two_peers();
    base.node_mut(uid(10)).unwrap().agent = Some(AgentMark {
        label: "Agent".into(),
        device: dev_a(),
    });
    let held = loro(3);
    seed(&held, &base).unwrap();

    let mut current = base.clone();
    current.node_mut(uid(10)).unwrap().agent = None;
    apply_local(&held, Some(&base), &current).unwrap();
    assert_eq!(to_document(&held).unwrap().nodes[&uid(10)].agent, None);
}

#[test]
fn an_unreadable_value_is_an_error() {
    let (_, a, _) = two_peers();
    let node = a
        .get_map("nodes")
        .ensure_mergeable_map(&uid(10).to_string())
        .unwrap();
    node.insert("content", "{not json").unwrap();
    assert_eq!(to_document(&a).unwrap_err().code(), "json");

    let bad_key = loro(4);
    let node = bad_key
        .get_map("nodes")
        .ensure_mergeable_map("not-a-uuid")
        .unwrap();
    for key in ["kind", "content", "placement", "lifecycle", "appearance"] {
        node.insert(key, "{}").unwrap();
    }
    assert!(to_document(&bad_key).is_err());
}

#[test]
fn a_loro_error_has_its_own_code() {
    let error = crate::types::Error::from(loro::LoroError::DecodeDataCorruptionError);
    assert_eq!(error.code(), "loro");
}

#[test]
fn without_a_base_a_closed_node_stays_closed() {
    let (doc, a, b) = two_peers();
    let mut closed = doc.clone();
    closed.remove(uid(10));
    apply_local(&b, Some(&doc), &closed).unwrap();
    exchange(&a, &b);

    apply_local(&a, None, &doc).unwrap();

    assert!(!to_document(&a).unwrap().nodes.contains_key(&uid(10)));
    assert!(is_closed(&a, uid(10)));
}

/// `doc` with the tab at `uid(10)` given an agent mark and an unknown key.
fn with_marks(doc: &Document) -> Document {
    let mut marked = doc.clone();
    let node = marked.node_mut(uid(10)).unwrap();
    node.agent = Some(AgentMark {
        label: "Agent".into(),
        device: dev_a(),
    });
    node.extra
        .insert("old_key".into(), serde_json::json!("from the closed tab"));
    marked
}

#[test]
fn a_node_added_again_after_a_close_holds_only_its_own_keys() {
    let (doc, a, b) = two_peers();
    let marked = with_marks(&doc);
    apply_local(&a, Some(&doc), &marked).unwrap();
    exchange(&a, &b);
    let mut closed = marked.clone();
    closed.remove(uid(10));
    apply_local(&b, Some(&marked), &closed).unwrap();
    exchange(&a, &b);
    assert!(is_closed(&a, uid(10)));

    // A restores the tab, without its marks, from a backup.
    let restored = doc.clone();
    apply_local(&a, Some(&closed), &restored).unwrap();
    exchange(&a, &b);

    for side in [&a, &b] {
        let back = to_document(side).unwrap();
        assert_eq!(back.nodes[&uid(10)], doc.nodes[&uid(10)]);
        let meta = node_meta(side, uid(10)).unwrap().unwrap();
        assert!(meta.native);
        assert!(meta.legacy.is_empty(), "the closed node's stamps must go");
    }
}

#[test]
fn an_unreadable_legacy_value_is_an_error() {
    let (_, a, _) = two_peers();
    a.get_map("nodes")
        .ensure_mergeable_map(&uid(10).to_string())
        .unwrap()
        .insert("legacy", "{not json")
        .unwrap();
    assert_eq!(node_meta(&a, uid(10)).unwrap_err().code(), "json");
}

/// Values written into a node another peer closes at the same time land in
/// its closed map, and the close holds whatever the Lamport order, as a
/// host's edit there does.
#[test]
fn values_written_beside_a_close_never_reopen_the_node() {
    let (_, a, b) = two_peers();
    // B makes many operations first, so its writes outrank A's close.
    for n in 0..50 {
        b.get_map("scratch").insert(&n.to_string(), n).unwrap();
    }
    crate::loro_doc::close_node(&a, uid(10)).unwrap();
    a.commit();
    let values = BTreeMap::from([("content".to_string(), Some("{\"name\":\"x\"}".to_string()))]);
    crate::loro_doc::write_values(&b, uid(10), &values, false).unwrap();
    let raw = BTreeMap::from([("restored".to_string(), loro::LoroValue::Bool(true))]);
    crate::loro_doc::write_raw(&b, uid(10), &raw).unwrap();
    b.commit();
    exchange(&a, &b);
    assert!(is_closed(&a, uid(10)));
    assert!(is_closed(&b, uid(10)));
}
