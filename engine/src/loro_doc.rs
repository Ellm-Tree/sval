// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! A [`Document`]'s nodes held in a Loro document, and the edits that carry a
//! host's changes into it (Loro sync spec, "The data model" and "The host's
//! interface stays").
//!
//! The root map `nodes` holds one mergeable map per node, keyed by the node's
//! UUID, so two devices that add the same UUID add one node. Each key of a
//! node's map holds one whole value, so it replaces as a whole and two
//! devices' edits to different groups both survive:
//!
//! - `kind`: the kind's name.
//! - `content`, `placement`, `lifecycle`, `appearance`: the group with its
//!   `_at` and `_by`, as the node's own JSON spells them.
//! - `source`, `agent`, `device_home`: the value. Absent while `None`.
//! - `touched`: `{at, by}`. Absent while never written.
//! - `extra`: the node's unrecognised keys. Absent while there are none.
//! - `native`: `true` once a local edit has added or changed the node.
//! - `legacy`: `{<group>: [by, at]}`, the stamps an old-format file gave each
//!   group, for the migration and the bridge alone.
//!
//! Every JSON value is a string with its objects' keys sorted, so a key
//! whose value did not change compares equal byte for byte. The root map `doc`
//! holds [`Document::extra`], one canonical JSON string per key.

use std::collections::{BTreeMap, BTreeSet};

use loro::{
    Container, ContainerID, ContainerTrait, ContainerType, LoroDoc, LoroMap, LoroValue,
    ValueOrContainer,
};
use serde_json::{Map, Value};

use crate::loro_file::OldView;
use crate::store::DeviceId;
use crate::types::{Content, Document, Error, Lifecycle, Node, NodeId, Timestamp};

const NODES: &str = "nodes";
const DOC: &str = "doc";
const KIND: &str = "kind";
const TOUCHED: &str = "touched";
const EXTRA: &str = "extra";
const NATIVE: &str = "native";
pub(crate) const LEGACY: &str = "legacy";

const SEEDS: &str = "seeds";
const VIEWS: &str = "views";

/// The fact groups whose stamps sit beside them in the node's JSON as
/// `<group>_at` and `<group>_by`.
const GROUPS: [&str; 4] = ["content", "placement", "lifecycle", "appearance"];

/// Values the node's JSON holds under their own key, absent while `None`.
const MARKS: [&str; 3] = ["source", "agent", "device_home"];

/// What the Loro document records about a node beside its values.
#[derive(Debug, Clone, PartialEq)]
pub struct NodeMeta {
    /// Whether a local edit on a device holding the node in Loro has added
    /// or changed it.
    pub native: bool,
    /// Each group's stamp from an old-format file, by group name: the four
    /// fact groups, `source` and `touched`.
    pub legacy: BTreeMap<String, (Option<DeviceId>, Timestamp)>,
}

/// The document Loro holds: its nodes and document-level fields, at the
/// current schema, with the bookkeeping of a document never written.
pub fn to_document(doc: &LoroDoc) -> Result<Document, Error> {
    let mut out = Document::new();
    let nodes = doc.get_map(NODES);
    for key in nodes.keys() {
        let Some(map) = node_map(&nodes, &key).filter(is_whole) else {
            continue;
        };
        let id = NodeId::parse_str(&key).map_err(|_| malformed("a node key is not a UUID"))?;
        out.nodes.insert(id, decode_node(&map)?);
    }
    let fields = doc.get_map(DOC);
    for key in fields.keys() {
        if let Some(text) = string_at(&fields, &key) {
            out.extra
                .insert(key.to_string(), serde_json::from_str(&text)?);
        }
    }
    Ok(out)
}

/// Carries the host's edits from `base`, the document last handed to it, to
/// `current` into Loro, then commits.
///
/// A node gone from `current` is closed as `close` closes it, a node new in it is added whole,
/// and a node in both has each key whose value differs set or removed. A
/// peer's change that arrived since `base` therefore stays, unless this
/// device changed the same key. A node a peer closed since `base` stays
/// closed. Every node added or changed is marked `native`.
///
/// A node new in `current` under a UUID Loro holds as closed is added again,
/// because the host put it there after the close, as restoring a backup of
/// the Workspaces does. Its map is Loro's container for that UUID, which
/// still holds the closed node's keys, so every key the added node lacks is
/// removed.
///
/// Without a base, every node and document-level field Loro lacks is added,
/// except a node Loro holds as closed, and nothing Loro holds is changed or
/// deleted.
///
/// Every node is encoded before the first write, so a failure partway
/// through can only be Loro's.
pub fn apply_local(
    doc: &LoroDoc,
    base: Option<&Document>,
    current: &Document,
) -> Result<(), Error> {
    let mut edits = Vec::new();
    for (id, node) in &current.nodes {
        let before = match base.and_then(|base| base.nodes.get(id)) {
            // The same node encodes to the same values, which write nothing.
            Some(was) if was == node && crate::sync_loro::memos_on() => continue,
            Some(was) => Some(encode_node(was)?),
            None => None,
        };
        edits.push((id.to_string(), before, encode_node(node)?));
    }

    let nodes = doc.get_map(NODES);
    for (key, before, after) in edits {
        if let Some(before) = before {
            let Some(map) = node_map(&nodes, &key) else {
                continue;
            };
            if write_changes(&map, &before, &after)? {
                map.insert(NATIVE, true)?;
            }
            continue;
        }
        let held = node_map(&nodes, &key).is_some();
        let restored = closed_key(&nodes, &key);
        if base.is_none() && (held || restored) {
            continue;
        }
        let map = nodes.ensure_mergeable_map(&key)?;
        if !held {
            let stale: Vec<String> = map
                .keys()
                .filter(|name| !after.contains_key(name.as_str()))
                .map(|name| name.to_string())
                .collect();
            for name in stale {
                map.delete(&name)?;
            }
        }
        write_all(&map, &after)?;
        map.insert(NATIVE, true)?;
    }

    let fields = doc.get_map(DOC);
    let after = encode_extra(&current.extra);
    match base {
        Some(base) => {
            for id in base
                .nodes
                .keys()
                .filter(|id| !current.nodes.contains_key(id))
            {
                close(&nodes, &id.to_string())?;
            }
            write_changes(&fields, &encode_extra(&base.extra), &after)?;
        }
        None => {
            for (key, value) in after {
                if fields.get(&key).is_none() {
                    fields.insert(&key, value)?;
                }
            }
        }
    }
    doc.commit();
    Ok(())
}

/// Adds every node and document-level field of `source` to Loro, each node
/// with its groups' stamps in `legacy`, then commits. A seeded node is not
/// marked `native`. Every node is encoded before the first write, as in
/// [`apply_local`].
pub fn seed(doc: &LoroDoc, source: &Document) -> Result<(), Error> {
    let mut adds = Vec::new();
    for (id, node) in &source.nodes {
        let mut values = encode_node(node)?;
        values.insert(
            LEGACY.to_string(),
            canonical(&serde_json::to_value(legacy_stamps(node))?),
        );
        adds.push((id.to_string(), values));
    }
    let nodes = doc.get_map(NODES);
    for (key, values) in adds {
        write_all(&nodes.ensure_mergeable_map(&key)?, &values)?;
    }
    write_all(&doc.get_map(DOC), &encode_extra(&source.extra))?;
    doc.commit();
    Ok(())
}

/// Closes the node at `key`, if Loro holds it: removes every value but its
/// kind and placement, then deletes it.
///
/// Loro keeps a deleted node's map, as it stood at the delete, in every
/// export, shallow snapshots included, and refuses any later edit to it
/// but [`clear_closed`]. The kind and placement stay, because a node filed
/// under a closed group is placed where the group stood ([`closed_node`]),
/// and they hold no address or name. A peer's edit made before it held the
/// close still lands in the closed map, until [`clear_closed`] empties it.
fn close(nodes: &LoroMap, key: &str) -> Result<(), Error> {
    let Some(map) = node_map(nodes, key) else {
        return Ok(());
    };
    let held: Vec<String> = map
        .keys()
        .filter(|name| !KEPT_AFTER_CLOSE.contains(&name.as_str()))
        .map(|name| name.to_string())
        .collect();
    for name in held {
        map.delete(&name)?;
    }
    nodes.delete(key)?;
    Ok(())
}

/// Closes the node `id` as a host's close does ([`apply_local`]), if Loro
/// holds it open. The caller commits.
pub fn close_node(doc: &LoroDoc, id: NodeId) -> Result<(), Error> {
    close(&doc.get_map(NODES), &id.to_string())
}

/// Writes into `doc`, which holds no node `id`, the close of `id` that
/// `from` holds: the kind and placement `from`'s closed map keeps, then the
/// close. `doc` then refuses the node as `from` does, and a node filed under
/// it goes where it stood. The caller commits.
pub(crate) fn copy_close(doc: &LoroDoc, from: &LoroDoc, id: NodeId) -> Result<(), Error> {
    let key = id.to_string();
    let cid = ContainerID::new_mergeable(&from.get_map(NODES).id(), &key, ContainerType::Map);
    let nodes = doc.get_map(NODES);
    let map = nodes.ensure_mergeable_map(&key)?;
    if let Some(Container::Map(closed)) = from.get_container(cid) {
        for name in KEPT_AFTER_CLOSE {
            if let Some(text) = string_at(&closed, name) {
                map.insert(name, text.as_str())?;
            }
        }
    }
    close(&nodes, &key)
}

/// Empties the map Loro keeps of the closed node `id`, with operations that
/// sync, so a trim past them drops the map from every export. The node
/// stays closed, and adding it again fills the same map. The caller
/// commits.
pub fn clear_closed(doc: &LoroDoc, id: NodeId) -> Result<(), Error> {
    let cid = ContainerID::new_mergeable(
        &doc.get_map(NODES).id(),
        &id.to_string(),
        ContainerType::Map,
    );
    doc.try_delete_root_container(cid)?;
    Ok(())
}

/// Writes again each key of a node of `held` that Loro holds open without
/// its kind or one of its groups, from `held`'s copy of it, and says whether
/// it wrote any. The caller commits.
///
/// A restore under a closed node's id writes its keys into the map
/// [`clear_closed`] empties, and a clear made at the same time on another
/// device can outrank some of them by Lamport order and delete them. Any
/// device holding the node mends it, and devices that mend it at once write
/// the values they hold.
pub fn mend_cleared(doc: &LoroDoc, held: &Document) -> Result<bool, Error> {
    let nodes = doc.get_map(NODES);
    let mut mended = false;
    for (id, node) in &held.nodes {
        let Some(map) = node_map(&nodes, &id.to_string()).filter(|map| !is_whole(map)) else {
            continue;
        };
        for (key, value) in encode_node(node)? {
            if map.get(&key).is_none() {
                map.insert(&key, value.as_str())?;
            }
        }
        map.insert(NATIVE, true)?;
        mended = true;
    }
    Ok(mended)
}

/// Whether an open node's map holds the kind and every group, which a host's
/// edit always writes and never removes. A map without one is a restore a
/// concurrent [`clear_closed`] cut into, which reads as no node until it is
/// mended ([`mend_cleared`]).
fn is_whole(map: &LoroMap) -> bool {
    [KIND]
        .iter()
        .chain(&GROUPS)
        .all(|key| map.get(key).is_some())
}

/// Every node Loro holds as closed whose map still holds a value.
///
/// Loro lists no key whose value was deleted, so the maps are read from
/// its state, where every container it holds stands by its id, the map of
/// each node ever held among them.
pub fn closed_holding_values(doc: &LoroDoc) -> Vec<NodeId> {
    closed_maps(doc, true)
}

/// Every node Loro holds as closed whose map its state still lists, empty
/// or not ([`closed_holding_values`]).
pub(crate) fn closed_nodes(doc: &LoroDoc) -> Vec<NodeId> {
    closed_maps(doc, false)
}

fn closed_maps(doc: &LoroDoc, holding: bool) -> Vec<NodeId> {
    let nodes = doc.get_map(NODES);
    let ContainerID::Root { name: prefix, .. } =
        ContainerID::new_mergeable(&nodes.id(), "", ContainerType::Map)
    else {
        return Vec::new();
    };
    let LoroValue::Map(all) = doc
        .inner()
        .app_state()
        .lock()
        .get_all_container_value_flat()
    else {
        return Vec::new();
    };
    all.iter()
        .filter(|(_, value)| matches!(value, LoroValue::Map(held) if !holding || !held.is_empty()))
        .filter_map(|(cid, _)| {
            let parsed = ContainerID::try_from(cid.as_str()).ok()?;
            let ContainerID::Root { name, .. } = &parsed else {
                return None;
            };
            let key = name.strip_prefix(prefix.as_str())?;
            let id = NodeId::parse_str(key).ok()?;
            let own = ContainerID::new_mergeable(&nodes.id(), key, ContainerType::Map);
            (own == parsed && closed_key(&nodes, key)).then_some(id)
        })
        .collect()
}

/// The keys [`close`] leaves in a closed node's map.
const KEPT_AFTER_CLOSE: [&str; 2] = [KIND, GROUPS[1]];

/// Whether Loro held `id` and it was deleted: its key has a last editor and
/// no value.
pub fn is_closed(doc: &LoroDoc, id: NodeId) -> bool {
    closed_key(&doc.get_map(NODES), &id.to_string())
}

/// The node `id` as Loro last held it before it was closed, with the kind
/// and placement a close keeps and every other group empty, or `None`
/// while it is open, was never held, its map was cleared
/// ([`clear_closed`]), or its last state does not read as a node. Loro keeps a deleted container's state, so every device that holds
/// the close reads the same node here.
pub fn closed_node(doc: &LoroDoc, id: NodeId) -> Option<Node> {
    let nodes = doc.get_map(NODES);
    let key = id.to_string();
    if !closed_key(&nodes, &key) {
        return None;
    }
    let cid = ContainerID::new_mergeable(&nodes.id(), &key, ContainerType::Map);
    let Container::Map(map) = doc.get_container(cid)? else {
        return None;
    };
    let mut fields = Map::new();
    for key in KEPT_AFTER_CLOSE {
        let text = string_at(&map, key)?;
        if key == KIND {
            fields.insert(KIND.into(), Value::String(text));
        } else if let Ok(Value::Object(held)) = serde_json::from_str(&text) {
            fields.extend(held);
        }
    }
    fields.insert(
        "content".into(),
        serde_json::to_value(Content::default()).ok()?,
    );
    fields.insert("content_at".into(), Value::from(0));
    fields.insert(
        "lifecycle".into(),
        serde_json::to_value(Lifecycle::default()).ok()?,
    );
    fields.insert("lifecycle_at".into(), Value::from(0));
    serde_json::from_value(Value::Object(fields)).ok()
}

fn closed_key(nodes: &LoroMap, key: &str) -> bool {
    nodes.get(key).is_none() && nodes.get_last_editor(key).is_some()
}

/// `native` and `legacy` for the node `id`, or `None` while Loro holds no
/// such node. A `legacy` value this build cannot read is an error: read as
/// no stamps, it would let the migration close a node on evidence it lacks.
pub fn node_meta(doc: &LoroDoc, id: NodeId) -> Result<Option<NodeMeta>, Error> {
    let Some(map) = node_map(&doc.get_map(NODES), &id.to_string()) else {
        return Ok(None);
    };
    let native = matches!(
        map.get(NATIVE),
        Some(ValueOrContainer::Value(LoroValue::Bool(true)))
    );
    let legacy = match string_at(&map, LEGACY) {
        Some(text) => serde_json::from_str(&text)?,
        None => BTreeMap::new(),
    };
    Ok(Some(NodeMeta { native, legacy }))
}

/// Every value the open node `id`'s map holds, by key, and whether it is
/// marked `native`, or `None` while Loro holds no such node.
pub(crate) fn held_values(doc: &LoroDoc, id: NodeId) -> Option<(BTreeMap<String, String>, bool)> {
    let map = node_map(&doc.get_map(NODES), &id.to_string())?;
    let values = map
        .keys()
        .filter_map(|key| string_at(&map, &key).map(|value| (key.to_string(), value)))
        .collect();
    let native = matches!(
        map.get(NATIVE),
        Some(ValueOrContainer::Value(LoroValue::Bool(true)))
    );
    Some((values, native))
}

/// Every value the open node `id`'s map holds, by key, whatever its type,
/// or `None` while Loro holds no such node.
pub(crate) fn raw_values(doc: &LoroDoc, id: NodeId) -> Option<BTreeMap<String, LoroValue>> {
    let map = node_map(&doc.get_map(NODES), &id.to_string())?;
    Some(
        map.keys()
            .filter_map(|key| match map.get(&key)? {
                ValueOrContainer::Value(value) => Some((key.to_string(), value)),
                ValueOrContainer::Container(_) => None,
            })
            .collect(),
    )
}

/// Writes each of `values` into the node `id`'s map as it is, adding the
/// node when Loro never held it, and writes nothing to one it holds as
/// closed. The caller commits.
pub(crate) fn write_raw(
    doc: &LoroDoc,
    id: NodeId,
    values: &BTreeMap<String, LoroValue>,
) -> Result<(), Error> {
    let nodes = doc.get_map(NODES);
    let key = id.to_string();
    if closed_key(&nodes, &key) {
        return Ok(());
    }
    let map = nodes.ensure_mergeable_map(&key)?;
    for (name, value) in values {
        map.insert(name, value.clone())?;
    }
    Ok(())
}

/// Writes each value of `values` into the node `id`'s map, where `None`
/// removes the key, and marks the node `native` when `native` is set. Adds
/// the node when Loro never held it, and writes nothing to one it holds as
/// closed. The caller commits.
pub(crate) fn write_values(
    doc: &LoroDoc,
    id: NodeId,
    values: &BTreeMap<String, Option<String>>,
    native: bool,
) -> Result<(), Error> {
    let nodes = doc.get_map(NODES);
    let key = id.to_string();
    if closed_key(&nodes, &key) {
        return Ok(());
    }
    let map = nodes.ensure_mergeable_map(&key)?;
    for (name, value) in values {
        match value {
            Some(value) => map.insert(name, value.as_str())?,
            None => map.delete(name)?,
        }
    }
    if let Some(Some(text)) = values.get(LEGACY) {
        mark_all(&map, &serde_json::from_str(text)?)?;
    }
    if native {
        map.insert(NATIVE, true)?;
    }
    Ok(())
}

/// The document-level fields Loro holds, by key, each as canonical JSON.
pub(crate) fn held_fields(doc: &LoroDoc) -> BTreeMap<String, String> {
    let fields = doc.get_map(DOC);
    fields
        .keys()
        .filter_map(|key| string_at(&fields, &key).map(|value| (key.to_string(), value)))
        .collect()
}

/// Sets each document-level field of `values`. The caller commits.
pub(crate) fn write_fields(doc: &LoroDoc, values: &BTreeMap<String, String>) -> Result<(), Error> {
    write_all(&doc.get_map(DOC), values)
}

/// Records that the operations of `peer` up to `end` are a migration's
/// seed ([`seeds`]). The caller commits.
pub(crate) fn register_seed(doc: &LoroDoc, peer: u64, end: i32) -> Result<(), Error> {
    doc.get_map(SEEDS)
        .insert(&peer.to_string(), i64::from(end))?;
    Ok(())
}

/// Each peer whose operations are a migration's seed, with how many of its
/// operations the seed made. The root map `seeds` holds them, keyed by the
/// peer in decimal.
pub(crate) fn seeds(doc: &LoroDoc) -> BTreeMap<u64, i32> {
    let seeds = doc.get_map(SEEDS);
    seeds
        .keys()
        .filter_map(|key| {
            let peer = key.parse().ok()?;
            match seeds.get(&key)? {
                ValueOrContainer::Value(LoroValue::I64(end)) => {
                    Some((peer, i32::try_from(end).ok()?))
                }
                _ => None,
            }
        })
        .collect()
}

/// Records `view`, the old view of the device whose seed is `peer`'s, in the
/// root map `views`, keyed by the peer in decimal: its watermarks, and its
/// node ids as one base64 text of their 16 bytes each, the least the
/// absence rule needs. The caller commits.
pub(crate) fn record_view(doc: &LoroDoc, peer: u64, view: &OldView) -> Result<(), Error> {
    use base64::Engine as _;
    let ids: Vec<u8> = view.ids.iter().flat_map(|id| *id.as_bytes()).collect();
    let text = serde_json::json!({
        "seen": view.seen,
        "ids": base64::engine::general_purpose::STANDARD.encode(ids),
    });
    doc.get_map(VIEWS)
        .insert(&peer.to_string(), canonical(&text).as_str())?;
    Ok(())
}

/// Every old view [`record_view`] recorded, by the seed's peer. One this
/// build cannot read is left out.
pub(crate) fn views(doc: &LoroDoc) -> BTreeMap<u64, OldView> {
    use base64::Engine as _;
    #[derive(serde::Deserialize)]
    struct Recorded {
        seen: BTreeMap<DeviceId, Timestamp>,
        ids: String,
    }
    let views = doc.get_map(VIEWS);
    views
        .keys()
        .filter_map(|key| {
            let peer = key.parse().ok()?;
            let recorded: Recorded = serde_json::from_str(&string_at(&views, &key)?).ok()?;
            let bytes = base64::engine::general_purpose::STANDARD
                .decode(recorded.ids)
                .ok()?;
            let ids = bytes
                .chunks(16)
                .map(|chunk| NodeId::from_slice(chunk).ok())
                .collect::<Option<_>>()?;
            Some((
                peer,
                OldView {
                    seen: recorded.seen,
                    ids,
                },
            ))
        })
        .collect()
}

/// A node's `legacy` stamps, by group.
pub(crate) type Legacy = BTreeMap<String, (Option<DeviceId>, Timestamp)>;

/// Every open node an old view's absence rule may close, and the `legacy`
/// stamps it holds.
pub(crate) fn legacies(doc: &LoroDoc) -> Vec<(NodeId, Legacy)> {
    let nodes = doc.get_map(NODES);
    nodes
        .keys()
        .filter_map(|key| {
            let id = NodeId::parse_str(&key).ok()?;
            let map = node_map(&nodes, &key)?;
            let legacy = serde_json::from_str(&string_at(&map, LEGACY)?).ok()?;
            Some((id, legacy))
        })
        .collect()
}

/// Settles what `side`, a version that never saw some seed `doc` holds,
/// holds differently from `doc`, and writes the result to `doc`.
///
/// - A node a seed of `missing` added, as `doc` holds it, and which `side`
///   holds as closed, is closed: the add never saw the close, and a close
///   beats an add.
/// - Of two values of a fact group, `source` or `touched` that differ, an
///   edit made in Loro beats a value from an old-format file, and of two
///   values from old-format files the one with the newer old-format stamp
///   stands, `legacy` recording it. A value is from an old-format file when
///   its stamp is one a seed or a settling recorded for its key
///   ([`write_legacy`]), and an edit made in Loro otherwise. Two edits made
///   in Loro stay in Loro's order. No stamp is weighed against any but
///   another old-format one.
///
/// The caller commits.
pub(crate) fn undo_seed_wins(doc: &LoroDoc, side: &LoroDoc, missing: &[u64]) -> Result<(), Error> {
    let nodes = doc.get_map(NODES);
    let theirs = side.get_map(NODES);
    let won = |editor: Option<u64>| editor.is_some_and(|peer| missing.contains(&peer));
    let keys: Vec<String> = nodes.keys().map(|key| key.to_string()).collect();
    for key in keys {
        if won(nodes.get_last_editor(&key)) && closed_key(&theirs, &key) {
            close(&nodes, &key)?;
            continue;
        }
        let (Some(map), Some(held)) = (node_map(&nodes, &key), node_map(&theirs, &key)) else {
            continue;
        };
        let mut legacy: Option<BTreeMap<String, (Option<DeviceId>, Timestamp)>> = None;
        for name in STAMPED {
            let (Some(value), Some(current)) = (string_at(&held, name), string_at(&map, name))
            else {
                continue;
            };
            if value == current {
                continue;
            }
            let (Some(stamp), Some(now)) = (stamp_in(name, &value), stamp_in(name, &current))
            else {
                continue;
            };
            let value_old = is_marked(&map, name, stamp);
            let take = match (value_old, is_marked(&map, name, now)) {
                (false, true) => true,
                (true, true) => (stamp.1, &value) > (now.1, &current),
                _ => false,
            };
            if !take {
                continue;
            }
            map.insert(name, value.as_str())?;
            if value_old {
                let legacy = match &mut legacy {
                    Some(legacy) => legacy,
                    None => legacy.insert(match string_at(&map, LEGACY) {
                        Some(text) => serde_json::from_str(&text)?,
                        None => BTreeMap::new(),
                    }),
                };
                legacy.insert(name.to_string(), stamp);
            }
        }
        if let Some(legacy) = legacy {
            write_legacy(&map, &legacy)?;
        }
    }
    Ok(())
}

/// The keys of a node's map whose values carry an old-format stamp.
pub(crate) const STAMPED: [&str; 6] = [
    "appearance",
    "content",
    "lifecycle",
    "placement",
    "source",
    TOUCHED,
];

/// The key of a node's map that marks `stamp` as one an old-format file
/// gave the key `name`. Marks are only ever added, so devices that mark at
/// once add to one set, and a mark stays whatever order writes to `legacy`
/// land in.
fn mark(name: &str, (by, at): (Option<DeviceId>, Timestamp)) -> String {
    let by = by.map(|by| by.to_string()).unwrap_or_default();
    format!("{OLD}{name}:{by}:{at}")
}

const OLD: &str = "old:";

/// The devices the document's old-format marks name, or `None` when it
/// holds no mark. A mark of an unattributed stamp names no device.
pub(crate) fn marked_writers(doc: &LoroDoc) -> Option<BTreeSet<DeviceId>> {
    let nodes = doc.get_map(NODES);
    let mut marked = false;
    let mut writers = BTreeSet::new();
    for key in nodes.keys() {
        let Some(map) = node_map(&nodes, &key) else {
            continue;
        };
        for name in map.keys() {
            let Some(mark) = name.strip_prefix(OLD) else {
                continue;
            };
            marked = true;
            let writer = mark
                .split_once(':')
                .and_then(|(_, rest)| rest.rsplit_once(':'))
                .and_then(|(by, _)| DeviceId::from_hex(by));
            writers.extend(writer);
        }
    }
    marked.then_some(writers)
}

/// Deletes every old-format mark the document holds. The caller commits.
pub(crate) fn drop_marks(doc: &LoroDoc) -> Result<(), Error> {
    let nodes = doc.get_map(NODES);
    for key in nodes.keys() {
        let Some(map) = node_map(&nodes, &key) else {
            continue;
        };
        let marks: Vec<String> = map
            .keys()
            .filter(|name| name.starts_with(OLD))
            .map(|name| name.to_string())
            .collect();
        for name in marks {
            map.delete(&name)?;
        }
    }
    Ok(())
}

/// Whether `map` marks `stamp` as one an old-format file gave `name`.
fn is_marked(map: &LoroMap, name: &str, stamp: (Option<DeviceId>, Timestamp)) -> bool {
    map.get(&mark(name, stamp)).is_some()
}

/// Whether the open node `id` holds `text` at `name` as an old-format file
/// gave it: its stamp is marked ([`write_legacy`]).
pub(crate) fn holds_as_old(doc: &LoroDoc, id: NodeId, name: &str, text: &str) -> bool {
    let Some(map) = node_map(&doc.get_map(NODES), &id.to_string()) else {
        return false;
    };
    stamp_in(name, text).is_some_and(|stamp| is_marked(&map, name, stamp))
}

/// Writes `legacy` as the node's `legacy` value and marks each stamp in it
/// as an old-format one.
fn write_legacy(
    map: &LoroMap,
    legacy: &BTreeMap<String, (Option<DeviceId>, Timestamp)>,
) -> Result<(), Error> {
    map.insert(LEGACY, canonical(&serde_json::to_value(legacy)?).as_str())?;
    mark_all(map, legacy)
}

fn mark_all(
    map: &LoroMap,
    legacy: &BTreeMap<String, (Option<DeviceId>, Timestamp)>,
) -> Result<(), Error> {
    for (name, stamp) in legacy {
        map.insert(&mark(name, *stamp), true)?;
    }
    Ok(())
}

/// The old-format stamp in the value `text` of the key `name`, which
/// [`legacy_stamps`] would record: a fact group's `<group>_at` and
/// `<group>_by`, or `at` and `by` in `source` and `touched`. `None` for a
/// key that carries none.
pub(crate) fn stamp_in(name: &str, text: &str) -> Option<(Option<DeviceId>, Timestamp)> {
    let value: Value = serde_json::from_str(text).ok()?;
    let (at, by) = match name {
        "source" | TOUCHED => (value.get("at")?, value.get("by")),
        group if GROUPS.contains(&group) => (
            value.get(format!("{group}_at").as_str())?,
            value.get(format!("{group}_by").as_str()),
        ),
        _ => return None,
    };
    let at = at.as_u64()?;
    let by = by.and_then(|by| serde_json::from_value(by.clone()).ok());
    Some((by, at))
}

/// Writes into Loro what an old-format pass changed from `before` to
/// `after`: a node it added, with its stamps in `legacy`
/// ([`legacy_stamps`]), each value it changed, with that value's stamp in
/// `legacy`, and a close for each node it removed. A node Loro holds as
/// closed takes no write. Nothing is marked `native`. The caller commits.
pub(crate) fn absorb_old(doc: &LoroDoc, before: &Document, after: &Document) -> Result<(), Error> {
    let nodes = doc.get_map(NODES);
    for (id, node) in &after.nodes {
        let key = id.to_string();
        if closed_key(&nodes, &key) {
            continue;
        }
        let now = encode_node(node)?;
        let stamps = legacy_stamps(node);
        match (before.nodes.get(id), node_map(&nodes, &key)) {
            (Some(was), Some(map)) => {
                let was_values = encode_node(was)?;
                write_changes(&map, &was_values, &now)?;
                let mut legacy: BTreeMap<String, (Option<DeviceId>, Timestamp)> =
                    match string_at(&map, LEGACY) {
                        Some(text) => serde_json::from_str(&text)?,
                        None => BTreeMap::new(),
                    };
                let was_stamps = legacy_stamps(was);
                for (group, stamp) in &stamps {
                    if was_stamps.get(group) != Some(stamp) {
                        legacy.insert((*group).to_string(), *stamp);
                    }
                }
                write_legacy(&map, &legacy)?;
            }
            _ => {
                let mut values = now;
                values.insert(
                    LEGACY.to_string(),
                    canonical(&serde_json::to_value(stamps)?),
                );
                write_all(&nodes.ensure_mergeable_map(&key)?, &values)?;
            }
        }
    }
    for id in before
        .nodes
        .keys()
        .filter(|id| !after.nodes.contains_key(id))
    {
        close(&nodes, &id.to_string())?;
    }
    Ok(())
}

/// Writes into Loro what an old-format file holds of the node `id`, as
/// `node`, and says whether it wrote anything. The caller commits.
///
/// - **Closed in Loro:** nothing. A close beats any edit an old device made
///   without seeing it, and old devices never see a Loro close.
/// - **Never held:** added whole, its stamps ([`legacy_stamps`]) in `legacy` and marked, unless
///   `closes` says an old view's absence rule closes a node with those
///   stamps: its device saw the node and closed it.
/// - **Open:** each value with an old-format stamp is set when the file's
///   stamp is newer than the old-format stamp of the value Loro holds, the
///   value text breaking a tie, and `legacy` takes it. A value edited in
///   Loro, one whose stamp no mark records, stands, and so does a value
///   removed in Loro. `legacy` takes the stamp of each value both hold
///   alike, so a `legacy` value that lost a concurrent write is put right.
/// - **Open with no old-format stamps:** nothing. The node was born or
///   restored in Loro, so every value is an edit made there, and a stamp
///   taken from a file, under whatever clock wrote it, would let an old
///   view's absence rule close it.
///
/// Nothing is marked `native`, and the node's other values are left alone.
pub(crate) fn absorb_node(
    doc: &LoroDoc,
    id: NodeId,
    node: &Node,
    closes: impl Fn(&Legacy) -> bool,
) -> Result<bool, Error> {
    let nodes = doc.get_map(NODES);
    let key = id.to_string();
    if closed_key(&nodes, &key) {
        return Ok(false);
    }
    let mut values = encode_node(node)?;
    let stamps: Legacy = legacy_stamps(node)
        .into_iter()
        .map(|(name, stamp)| (name.to_string(), stamp))
        .collect();
    let Some(map) = node_map(&nodes, &key) else {
        if closes(&stamps) {
            return Ok(false);
        }
        values.insert(
            LEGACY.to_string(),
            canonical(&serde_json::to_value(&stamps)?),
        );
        write_all(&nodes.ensure_mergeable_map(&key)?, &values)?;
        return Ok(true);
    };
    let held: Legacy = match string_at(&map, LEGACY) {
        Some(text) => serde_json::from_str(&text)?,
        None => BTreeMap::new(),
    };
    if held.is_empty() {
        return Ok(false);
    }
    let mut legacy = held.clone();
    let mut wrote = false;
    for name in STAMPED {
        let (Some(text), Some(stamp)) = (values.get(name), stamps.get(name)) else {
            continue;
        };
        match string_at(&map, name) {
            Some(current) if current == *text => {}
            Some(current) => {
                let Some(was) = stamp_in(name, &current).filter(|was| is_marked(&map, name, *was))
                else {
                    continue;
                };
                if (stamp.1, text) <= (was.1, &current) {
                    continue;
                }
                map.insert(name, text.as_str())?;
                wrote = true;
            }
            None if held.contains_key(name) => continue,
            None => {
                map.insert(name, text.as_str())?;
                wrote = true;
            }
        }
        legacy.insert(name.to_string(), *stamp);
    }
    let unmarked = legacy
        .iter()
        .any(|(name, stamp)| !is_marked(&map, name, *stamp));
    if legacy != held || unmarked {
        write_legacy(&map, &legacy)?;
        wrote = true;
    }
    Ok(wrote)
}

/// The node's values by Loro key.
fn encode_node(node: &Node) -> Result<BTreeMap<String, String>, Error> {
    let Value::Object(mut fields) = serde_json::to_value(node)? else {
        return Err(malformed("a node does not serialise to an object"));
    };
    let mut out = BTreeMap::new();
    if let Some(Value::String(kind)) = fields.remove(KIND) {
        out.insert(KIND.to_string(), kind);
    }
    for group in GROUPS {
        let mut held = Map::new();
        for name in [
            group.to_string(),
            format!("{group}_at"),
            format!("{group}_by"),
        ] {
            if let Some(value) = fields.remove(&name) {
                held.insert(name, value);
            }
        }
        out.insert(group.to_string(), canonical(&Value::Object(held)));
    }
    for mark in MARKS {
        if let Some(value) = fields.remove(mark) {
            out.insert(mark.to_string(), canonical(&value));
        }
    }
    let at = fields.remove("touched_at");
    let by = fields.remove("touched_by");
    if at.is_some() || by.is_some() {
        let mut touched = Map::new();
        touched.insert("at".into(), at.unwrap_or(Value::from(0)));
        if let Some(by) = by {
            touched.insert("by".into(), by);
        }
        out.insert(TOUCHED.to_string(), canonical(&Value::Object(touched)));
    }
    // What is left is the node's `extra`, flattened into its JSON.
    if !fields.is_empty() {
        out.insert(EXTRA.to_string(), canonical(&Value::Object(fields)));
    }
    Ok(out)
}

/// The node `map` holds, rebuilt through the node's own JSON so every
/// default and unrecognised field reads as it does from a file.
fn decode_node(map: &LoroMap) -> Result<Node, Error> {
    let mut fields = Map::new();
    if let Some(kind) = string_at(map, KIND) {
        fields.insert(KIND.into(), Value::String(kind));
    }
    for key in GROUPS.into_iter().chain([EXTRA]) {
        if let Some(text) = string_at(map, key) {
            let Value::Object(held) = serde_json::from_str(&text)? else {
                return Err(malformed("a group is not an object"));
            };
            fields.extend(held);
        }
    }
    for mark in MARKS {
        if let Some(text) = string_at(map, mark) {
            fields.insert(mark.into(), serde_json::from_str(&text)?);
        }
    }
    if let Some(text) = string_at(map, TOUCHED) {
        let Value::Object(mut touched) = serde_json::from_str(&text)? else {
            return Err(malformed("touched is not an object"));
        };
        if let Some(at) = touched.remove("at") {
            fields.insert("touched_at".into(), at);
        }
        if let Some(by) = touched.remove("by") {
            fields.insert("touched_by".into(), by);
        }
    }
    Ok(serde_json::from_value(Value::Object(fields))?)
}

fn encode_extra(extra: &BTreeMap<String, Value>) -> BTreeMap<String, String> {
    extra
        .iter()
        .map(|(key, value)| (key.clone(), canonical(value)))
        .collect()
}

/// Each group's stamp as `[by, at]`. `source` and `touched` appear only once
/// written, as they do in the node's JSON.
pub(crate) fn legacy_stamps(node: &Node) -> BTreeMap<&'static str, (Option<DeviceId>, Timestamp)> {
    let mut out = BTreeMap::from([
        ("content", (node.content_by, node.content_at)),
        ("placement", (node.placement_by, node.placement_at)),
        ("lifecycle", (node.lifecycle_by, node.lifecycle_at)),
        ("appearance", (node.appearance_by, node.appearance_at)),
    ]);
    if let Some(source) = &node.source {
        out.insert("source", (Some(source.by), source.at));
    }
    if node.touched_at != 0 || node.touched_by.is_some() {
        out.insert(TOUCHED, (node.touched_by, node.touched_at));
    }
    out
}

/// Sets each key of `after` whose value differs from `before`, and removes
/// each key of `before` that `after` lacks. Whether anything changed.
fn write_changes(
    map: &LoroMap,
    before: &BTreeMap<String, String>,
    after: &BTreeMap<String, String>,
) -> Result<bool, Error> {
    let mut changed = false;
    for (key, value) in after {
        if before.get(key) != Some(value) {
            map.insert(key, value.as_str())?;
            changed = true;
        }
    }
    for key in before.keys().filter(|key| !after.contains_key(*key)) {
        map.delete(key)?;
        changed = true;
    }
    Ok(changed)
}

fn write_all(map: &LoroMap, values: &BTreeMap<String, String>) -> Result<(), Error> {
    for (key, value) in values {
        map.insert(key, value.as_str())?;
    }
    if let Some(text) = values.get(LEGACY) {
        mark_all(map, &serde_json::from_str(text)?)?;
    }
    Ok(())
}

/// The node held at `key`, or `None` while there is none.
fn node_map(nodes: &LoroMap, key: &str) -> Option<LoroMap> {
    match nodes.get(key)? {
        ValueOrContainer::Container(Container::Map(map)) => Some(map),
        _ => None,
    }
}

fn string_at(map: &LoroMap, key: &str) -> Option<String> {
    match map.get(key)? {
        ValueOrContainer::Value(LoroValue::String(text)) => Some(text.as_ref().to_string()),
        _ => None,
    }
}

/// `value` as JSON text with every object's keys in byte order, which
/// `Value`'s map keeps because this crate does not enable serde_json's
/// `preserve_order`. Sval's canonical encoding (spec §5.3) would not do: it
/// spells a float in a form JSON cannot read back.
fn canonical(value: &Value) -> String {
    value.to_string()
}

fn malformed(what: &str) -> Error {
    Error::Json(<serde_json::Error as serde::de::Error>::custom(what))
}
