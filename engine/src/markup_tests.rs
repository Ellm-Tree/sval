// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! The `markup` document's behaviour (markup spec §1): one page node per
//! address, replies under their note, an edit and a drag that never
//! compete, deletes, and what a host may send.

use crate::ops::apply_batch;
use crate::store::DeviceId;
use crate::types::test_support::{dev_a, dev_b, read_both_ways};
use crate::types::{Document, NodeId, NodeKind, Offset, Timestamp, markup_page_id};
use serde_json::{Value, json};

const PAGE: &str = "https://example.com/article";

fn note(text: &str) -> Value {
    json!({ "type": "Annotation", "motivation": "commenting",
            "body": { "type": "TextualBody", "value": text } })
}

fn id(n: u128) -> NodeId {
    NodeId::from_u128(0xca11_0000 + n)
}

fn markup_note(doc: &mut Document, n: u128, text: &str, by: DeviceId, now: Timestamp) -> NodeId {
    doc.add_markup_note(id(n), PAGE, None, note(text), None, by, now)
}

fn reply(doc: &mut Document, n: u128, to: NodeId, text: &str, by: DeviceId, now: Timestamp) {
    doc.add_markup_note(id(n), PAGE, Some(to), note(text), None, by, now);
}

/// Two devices that have each seen the other up to `at`.
fn two_peers(at: Timestamp) -> (Document, Document) {
    let (mut a, mut b) = (Document::new(), Document::new());
    a.stamp_write(dev_a(), at);
    b.stamp_write(dev_b(), at);
    a.seen.insert(dev_b(), at);
    b.seen.insert(dev_a(), at);
    (a, b)
}

fn rows(doc: &Document, page: &str) -> Vec<Value> {
    serde_json::from_str(&crate::views::markup_json(doc, page).unwrap()).unwrap()
}

fn text(doc: &Document, markup_note: NodeId) -> String {
    doc.node(markup_note)
        .unwrap()
        .content
        .annotation
        .as_ref()
        .unwrap()["body"]["value"]
        .as_str()
        .unwrap()
        .to_string()
}

#[test]
fn a_page_s_markup_share_one_page_node_keyed_by_its_address() {
    let mut doc = Document::new();
    let first = markup_note(&mut doc, 1, "one", dev_a(), 5);
    let second = markup_note(&mut doc, 2, "two", dev_a(), 6);

    let page = markup_page_id(PAGE);
    let pages: Vec<_> = doc
        .nodes
        .values()
        .filter(|n| n.kind == NodeKind::MarkupPage)
        .collect();
    assert_eq!(pages.len(), 1);
    assert_eq!(pages[0].content.url.as_deref(), Some(PAGE));
    for c in [first, second] {
        assert_eq!(doc.node(c).unwrap().placement.parent, Some(page));
    }
}

#[test]
fn two_devices_adding_a_page_s_first_markup_note_meet_on_one_page() {
    let (mut a, mut b) = two_peers(1);
    let on_a = markup_note(&mut a, 1, "from a", dev_a(), 5);
    let on_b = markup_note(&mut b, 2, "from b", dev_b(), 6);
    a.stamp_write(dev_a(), 7);
    b.stamp_write(dev_b(), 8);

    let merged = read_both_ways(&a, &b);
    let ids: Vec<String> = rows(&merged, PAGE)
        .iter()
        .map(|r| r["id"].as_str().unwrap().to_string())
        .collect();
    assert_eq!(ids, [on_a.to_string(), on_b.to_string()]);
    assert_eq!(
        merged
            .nodes
            .values()
            .filter(|n| n.kind == NodeKind::MarkupPage)
            .count(),
        1
    );
}

#[test]
fn a_reply_reads_as_an_answer_to_its_markup_note_on_the_same_page() {
    let mut doc = Document::new();
    let to = markup_note(&mut doc, 1, "check this claim", dev_a(), 5);
    reply(&mut doc, 2, to, "the source says otherwise", dev_a(), 6);

    let rows = rows(&doc, PAGE);
    assert_eq!(rows.len(), 2);
    assert_eq!(rows[0]["replyTo"], Value::Null);
    assert_eq!(rows[1]["replyTo"], to.to_string());
    assert_eq!(doc.page_of_markup_note(id(2)), Some(markup_page_id(PAGE)));
}

#[test]
fn another_page_s_markup_are_not_read() {
    let mut doc = Document::new();
    markup_note(&mut doc, 1, "here", dev_a(), 5);
    doc.add_markup_note(
        id(2),
        "https://example.com/other",
        None,
        note("there"),
        None,
        dev_a(),
        6,
    );
    assert_eq!(rows(&doc, PAGE).len(), 1);
    assert_eq!(rows(&doc, "https://example.com/none").len(), 0);
}

#[test]
fn an_edit_on_one_device_survives_a_drag_on_another() {
    let (mut a, b) = two_peers(1);
    let c = markup_note(&mut a, 1, "first words", dev_a(), 5);
    a.stamp_write(dev_a(), 6);
    let mut b = read_both_ways(&a, &b);

    a.set_markup_note(c, note("better words"), dev_a(), 10);
    b.set_markup_note_offset(c, Offset { x: 40.0, y: -12.0 }, dev_b(), 11);
    a.stamp_write(dev_a(), 12);
    b.stamp_write(dev_b(), 13);

    let merged = read_both_ways(&a, &b);
    assert_eq!(text(&merged, c), "better words");
    assert_eq!(
        merged.node(c).unwrap().placement.offset,
        Some(Offset { x: 40.0, y: -12.0 })
    );
}

#[test]
fn removing_a_markup_note_removes_its_replies_in_the_same_write() {
    let mut doc = Document::new();
    let to = markup_note(&mut doc, 1, "a to-do", dev_a(), 5);
    reply(&mut doc, 2, to, "done", dev_a(), 6);
    let remove = json!([{ "kind": "remove", "id": to.to_string() }]);
    apply_batch(&mut doc, &remove.to_string(), dev_a().as_bytes(), 7.0).unwrap();
    assert!(rows(&doc, PAGE).is_empty());
}

#[test]
fn a_reply_made_while_another_device_deleted_its_markup_note_keeps_the_thread() {
    let (mut a, b) = two_peers(1);
    let to = markup_note(&mut a, 1, "check this", dev_a(), 5);
    a.stamp_write(dev_a(), 6);
    let mut b = read_both_ways(&a, &b);
    b.stamp_write(dev_b(), 7);
    a.seen.insert(dev_b(), 7);

    // A deletes the note while B, which has not seen that, answers it.
    a.remove(to);
    a.stamp_write(dev_a(), 20);
    reply(&mut b, 2, to, "checked", dev_b(), 21);
    b.stamp_write(dev_b(), 22);

    let merged = read_both_ways(&a, &b);
    let rows = rows(&merged, PAGE);
    assert_eq!(rows.len(), 2, "the reply arrives with the note it answers");
    assert_eq!(rows[1]["replyTo"], to.to_string());
}

#[test]
fn a_markup_note_its_record_and_its_offset_round_trip_through_json() {
    let mut doc = Document::new();
    let c = doc.add_markup_note(
        id(1),
        PAGE,
        None,
        note("kept"),
        Some(Offset { x: 1.5, y: 2.0 }),
        dev_a(),
        5,
    );
    let back = Document::from_json(&doc.to_json().unwrap()).unwrap();
    assert_eq!(back.node(c).unwrap().kind, NodeKind::MarkupNote);
    assert_eq!(text(&back, c), "kept");
    assert_eq!(
        back.node(c).unwrap().placement.offset,
        Some(Offset { x: 1.5, y: 2.0 })
    );
    let json: Value = serde_json::from_str(&doc.to_json().unwrap()).unwrap();
    assert_eq!(
        json["nodes"][markup_page_id(PAGE).to_string()]["kind"],
        "markupPage"
    );
}

// --- what a host may send ------------------------------------------------

fn add(n: u128, parent: Option<NodeId>, annotation: &str) -> Value {
    json!({ "kind": "addMarkupNote", "id": id(n).to_string(), "page": PAGE,
            "parent": parent.map(|p| p.to_string()), "annotationJson": annotation })
}

fn refusal(doc: &mut Document, op: Value) -> (&'static str, Option<&'static str>) {
    let err = apply_batch(doc, &json!([op]).to_string(), dev_a().as_bytes(), 9.0).unwrap_err();
    (err.code, err.reason.map(|r| r.as_str()))
}

#[test]
fn a_host_s_markup_note_is_added_set_and_moved_through_operations() {
    let mut doc = Document::new();
    let ops = json!([
        add(1, None, &note("first").to_string()),
        { "kind": "setMarkupNote", "id": id(1).to_string(),
          "annotationJson": note("second").to_string() },
        { "kind": "setMarkupNoteOffset", "id": id(1).to_string(), "x": 8.0, "y": 9.0 },
    ]);
    apply_batch(&mut doc, &ops.to_string(), dev_a().as_bytes(), 5.0).unwrap();
    assert_eq!(text(&doc, id(1)), "second");
    assert_eq!(
        doc.node(id(1)).unwrap().placement.offset,
        Some(Offset { x: 8.0, y: 9.0 })
    );
}

#[test]
fn a_record_that_is_not_a_json_object_or_is_too_large_is_refused() {
    let mut doc = Document::new();
    let bad = Some("bad_annotation");
    assert_eq!(refusal(&mut doc, add(1, None, "[1]")).1, bad);
    assert_eq!(refusal(&mut doc, add(1, None, "{")).1, bad);
    let huge = json!({ "body": "x".repeat(40 * 1024) }).to_string();
    assert_eq!(refusal(&mut doc, add(1, None, &huge)).1, bad);
    assert!(rows(&doc, PAGE).is_empty());
}

#[test]
fn a_record_and_a_page_at_their_limits_are_kept() {
    let mut doc = Document::new();
    // A JSON object exactly 32 KiB long.
    let pad = 32 * 1024 - r#"{"p":""}"#.len();
    let record = json!({ "p": "x".repeat(pad) }).to_string();
    assert_eq!(record.len(), 32 * 1024);
    let page = format!("https://e.example/{}", "x".repeat(8 * 1024 - 18));
    assert_eq!(page.len(), 8 * 1024);
    let op = json!({ "kind": "addMarkupNote", "id": id(1).to_string(), "page": page,
                     "annotationJson": record });
    apply_batch(&mut doc, &json!([op]).to_string(), dev_a().as_bytes(), 9.0).unwrap();

    let over = json!({ "p": "x".repeat(pad + 1) }).to_string();
    assert_eq!(
        refusal(&mut doc, add(2, None, &over)).1,
        Some("bad_annotation")
    );
    let long = json!({ "kind": "addMarkupNote", "id": id(3).to_string(),
                       "page": format!("{page}y"), "annotationJson": "{}" });
    assert_eq!(refusal(&mut doc, long).1, Some("bad_markup_page"));
}

#[test]
fn an_empty_or_overlong_page_address_is_refused() {
    let mut doc = Document::new();
    for page in [String::new(), "x".repeat(9 * 1024)] {
        let op = json!({ "kind": "addMarkupNote", "id": id(1).to_string(), "page": page,
                         "annotationJson": "{}" });
        assert_eq!(refusal(&mut doc, op).1, Some("bad_markup_page"));
    }
}

#[test]
fn a_reply_to_anything_but_a_markup_note_is_refused() {
    let mut doc = Document::new();
    markup_note(&mut doc, 1, "here", dev_a(), 5);
    let page = markup_page_id(PAGE);
    assert_eq!(
        refusal(&mut doc, add(2, Some(page), "{}")).1,
        Some("not_a_markup_note")
    );
    assert_eq!(
        refusal(&mut doc, add(2, Some(id(99)), "{}")).0,
        "no_such_node"
    );
}

#[test]
fn the_markup_note_setters_refuse_a_node_that_is_not_a_markup_note() {
    let mut doc = Document::new();
    doc.add_workspace("W", None, id(50), dev_a(), 1);
    let set = json!({ "kind": "setMarkupNote", "id": id(50).to_string(), "annotationJson": "{}" });
    let drag =
        json!({ "kind": "setMarkupNoteOffset", "id": id(50).to_string(), "x": 1.0, "y": 1.0 });
    assert_eq!(refusal(&mut doc, set).1, Some("not_a_markup_note"));
    assert_eq!(refusal(&mut doc, drag).1, Some("not_a_markup_note"));
}

#[test]
fn a_markup_note_at_an_id_in_use_is_refused() {
    let mut doc = Document::new();
    markup_note(&mut doc, 1, "here", dev_a(), 5);
    assert_eq!(refusal(&mut doc, add(1, None, "{}")).0, "id_in_use");
    assert_eq!(text(&doc, id(1)), "here");
}

#[test]
fn every_page_with_notes_is_listed_with_its_own_notes_counted() {
    let mut doc = Document::new();
    let other = "https://example.com/other";
    let first = markup_note(&mut doc, 1, "one", dev_a(), 1);
    reply(&mut doc, 2, first, "a reply", dev_a(), 2);
    markup_note(&mut doc, 3, "two", dev_a(), 3);
    doc.add_markup_note(id(4), other, None, note("elsewhere"), None, dev_a(), 4);
    let pages: serde_json::Value =
        serde_json::from_str(&crate::views::markup_pages_json(&doc).unwrap()).unwrap();
    assert_eq!(
        pages,
        serde_json::json!([
            { "page": PAGE, "notes": 2 },
            { "page": other, "notes": 1 },
        ])
    );
}
