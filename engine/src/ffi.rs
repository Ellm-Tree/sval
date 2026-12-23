// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! The mobile apps' boundary: the calls `crate::wasm` gives the desktop,
//! exported through UniFFI for Swift and Kotlin.
//!
//! Each export calls the same checked function its WASM twin calls, so a
//! phone and a desktop refuse the same input with the same `code` and
//! `reason`. Storage stays inverted as `docs/host-contract.md` §1 describes:
//! the app lists and reads the files, hands them to [`SvalDocument::sync`],
//! and writes back the one file it returns.

use crate::crypto::Key;
use crate::direct::{Connection, Event};
use crate::failure::{Failure, Invalid, Reason};
use crate::host::{JsSyncReport, give_trim_inputs, own_device_path, run_sync_to};
use crate::ops::{apply_batch, parse_device_id, parse_markup_page, parse_timestamp};
use crate::sync::Target;
use crate::tree;
use crate::types::{Document, NodeId, NodeKind};
use crate::views::{favorites_json, markup_json, markup_pages_json, shards_json, visits_json};
use std::collections::{BTreeMap, BTreeSet, HashMap, VecDeque};
use std::sync::{Arc, Mutex, MutexGuard};

/// A refusal, as `docs/host-contract.md` §8 spells it for every host.
#[derive(Debug, thiserror::Error, uniffi::Error)]
pub enum EngineError {
    #[error("{code}: {message}")]
    Refused {
        code: String,
        reason: Option<String>,
        message: String,
    },
}

impl From<Failure> for EngineError {
    fn from(failure: Failure) -> Self {
        EngineError::Refused {
            code: failure.code.to_owned(),
            reason: failure.reason.map(|reason| reason.as_str().to_owned()),
            message: failure.message,
        }
    }
}

fn refused(err: impl Into<Failure>) -> EngineError {
    EngineError::from(err.into())
}

/// One file the app read from the directory [`sync_prefix`] names.
#[derive(Clone, uniffi::Record)]
pub struct PeerFile {
    pub path: String,
    pub bytes: Vec<u8>,
}

/// What one sync pass produced: the report as the JSON every host reads
/// (`docs/host-contract.md` §7), and the file, if any, the app writes back
/// atomically.
#[derive(Debug, uniffi::Record)]
pub struct SyncResult {
    pub report_json: String,
    pub write_path: Option<String>,
    pub write_bytes: Option<Vec<u8>>,
}

/// One row of [`SvalDocument::outline`]: a node with its depth, in the order
/// a tree view draws it.
#[derive(uniffi::Record)]
#[cfg_attr(test, derive(Debug, PartialEq))]
pub struct OutlineRow {
    pub id: String,
    pub parent_id: Option<String>,
    pub depth: u32,
    /// The node's kind, a kind a newer build wrote included: a workspace,
    /// group or split holds whatever a merge put in it.
    pub kind: NodeKind,
    pub name: String,
    pub url: Option<String>,
    /// The tab's icon as the content group holds it, which a host writing
    /// the group (`setContent`) sends back unchanged.
    pub icon: Option<String>,
    /// Whether the address stays on this device, sent back
    /// as `icon` is.
    pub local: bool,
    pub emoji: Option<String>,
    /// The name a user gave a tab, shown in place of its page's title
    /// (spec §5.1).
    pub label: Option<String>,
    /// The colour a Workspace or group carries: a preset's token, such as
    /// `blue`, or a custom colour's JSON.
    pub color: Option<String>,
    /// How see-through a Workspace's window is, 0...1, which a host that
    /// writes the appearance group back must carry.
    pub transparency: Option<f64>,
    pub pinned: bool,
    /// The label of the agent whose Workspace this is, which the switcher
    /// groups agent Workspaces under (agent-control spec §3.5). Empty for
    /// an agent with no label; absent for the user's own.
    pub agent: Option<String>,
    /// The device that paired the agent whose Workspace this is, as its 16
    /// bytes; absent for the user's own. Other devices name it after the
    /// agent's label (agent-control spec §3.5).
    pub agent_device: Option<Vec<u8>>,
    /// The device whose own Workspace this is, as its 16
    /// bytes; absent for every other Workspace.
    pub device: Option<Vec<u8>>,
    /// Whether this Workspace, tab or pin keeps a cookie jar of its own.
    pub isolated: bool,
    /// A split's pane widths, one percentage per pane in pane order
    /// (split-view spec §5.1); absent means equal widths.
    pub shares: Option<Vec<f64>>,
    /// A tab's Back list, nearest page first, while it was read at `url`
    /// (`Content::current_trail`).
    #[uniffi(default)]
    pub back: Vec<TrailStep>,
    /// A tab's Forward list, as `back` is.
    #[uniffi(default)]
    pub forward: Vec<TrailStep>,
    /// What a group that is a Satellite Feed reads (feeds spec §1.1); absent
    /// for every other node.
    #[uniffi(default)]
    pub source: Option<FeedSource>,
}

/// A Satellite Feed's source group, which each device fetches for itself.
#[derive(Clone, uniffi::Record)]
#[cfg_attr(test, derive(Debug, PartialEq))]
pub struct FeedSource {
    pub service: String,
    pub host: String,
    pub query: String,
    pub every_minutes: u32,
    /// Whether a read item leaves the feed.
    pub hide_read: bool,
}

/// One page of a tab's Back or Forward list.
#[derive(Clone, uniffi::Record)]
#[cfg_attr(test, derive(Debug, PartialEq))]
pub struct TrailStep {
    pub url: String,
    pub name: String,
}

/// One pin or pinned folder of [`SvalDocument::pins_all`].
#[derive(uniffi::Record)]
#[cfg_attr(test, derive(Debug, PartialEq))]
pub struct PinRow {
    pub id: String,
    /// The favorite's guid, which keys its page (pins spec §13).
    pub guid: String,
    /// `favorite` or `folder`.
    pub kind: String,
    pub name: String,
    pub url: Option<String>,
    /// Whether the address stays on this device.
    pub local: bool,
    /// The pinned folder a pin sits in, at any depth; absent for a slot of
    /// the row itself.
    pub folder: Option<String>,
    /// The Workspaces a slot of the row shows in, absent for every one. A
    /// pin in a folder has none of its own (pins spec §7).
    pub scope: Option<Vec<String>>,
}

/// The node id of the visit device `device_id` made to `url` at
/// `visited_at` (history-sync spec §3), which a host names to set its title.
#[uniffi::export]
pub fn visit_id(device_id: Vec<u8>, url: String, visited_at: f64) -> Result<String, EngineError> {
    let device = parse_device_id(&device_id).map_err(refused)?;
    let at = parse_timestamp(visited_at).map_err(refused)?;
    Ok(crate::types::visit_id(device, &url, at).to_string())
}

/// The node id of the favorite whose guid is `guid` (favorites-native spec
/// §3), which a host adding one names in the same batch.
#[uniffi::export]
pub fn favorite_id(guid: String) -> String {
    crate::types::favorite_id(&guid).to_string()
}

/// The node id of setting `key` in the `settings` document (settings-sync
/// spec §2), which a host names to remove a setting named for a site.
#[uniffi::export]
pub fn setting_id(key: String) -> String {
    crate::types::setting_id(&key).to_string()
}

/// The node id of the page node for the address `page` in the `markup`
/// document (markup spec §1), which a host removes with the page's last
/// note.
#[uniffi::export]
pub fn markup_page_id(page: String) -> Result<String, EngineError> {
    let page = parse_markup_page(&page).map_err(refused)?;
    Ok(crate::types::markup_page_id(page).to_string())
}

/// Appends every favorite under `folder`, depth first in folder order, each
/// naming `top`, the pinned folder: a pin in a subfolder is a pin as one in
/// the folder is (pins spec §6).
#[expect(clippy::too_many_arguments)]
fn pins_inside(
    doc: &Document,
    index: &tree::ChildIndex,
    folder: NodeId,
    top: NodeId,
    depth: usize,
    shown: &dyn Fn(&crate::types::Node) -> bool,
    row: &dyn Fn(NodeId, &crate::types::Node, Option<NodeId>) -> PinRow,
    out: &mut Vec<PinRow>,
) {
    if depth >= 32 {
        return;
    }
    for id in index.children(folder) {
        let node = &doc.nodes[id];
        if !shown(node) {
            continue;
        }
        if node.kind == NodeKind::Folder {
            pins_inside(doc, index, *id, top, depth + 1, shown, row, out);
        } else {
            out.push(row(*id, node, Some(top)));
        }
    }
}

/// The pins Workspace `workspace` shows ([`SvalDocument::pins_all`]).
fn pins_of(
    doc: &Document,
    index: &tree::ChildIndex,
    workspace: &String,
    workspaces: &[String],
) -> Vec<PinRow> {
    let shown = |node: &crate::types::Node| match node.kind {
        NodeKind::Folder => true,
        NodeKind::Favorite => node.content.url.as_deref().is_some_and(|url| {
            !url.trim_start()
                .to_ascii_lowercase()
                .starts_with("javascript:")
        }),
        _ => false,
    };
    let row = |id: NodeId, node: &crate::types::Node, folder: Option<NodeId>| PinRow {
        id: id.to_string(),
        guid: node.content.guid.clone().unwrap_or_default(),
        kind: if node.kind == NodeKind::Folder {
            "folder"
        } else {
            "favorite"
        }
        .into(),
        name: node.content.name.clone(),
        url: node.content.url.clone(),
        local: node.content.local,
        folder: folder.map(|f| f.to_string()),
        scope: folder
            .is_none()
            .then(|| {
                node.lifecycle
                    .pin_scope
                    .as_ref()
                    .map(|s| s.iter().cloned().collect())
            })
            .flatten(),
    };
    // The pins root's children, in the tree's order, are the row
    // (pins-root spec §3).
    let root = crate::types::favorite_id(crate::types::PINS_GUID);
    let slots = index
        .children(root)
        .iter()
        .map(|id| (id, &doc.nodes[id]))
        .filter(|(_, n)| shown(n))
        .filter(|(_, n)| {
            let live: Vec<_> = n
                .lifecycle
                .pin_scope
                .iter()
                .flatten()
                .filter(|id| workspaces.contains(id))
                .collect();
            live.is_empty() || live.contains(&workspace)
        });
    let mut out = Vec::new();
    for (id, node) in slots {
        out.push(row(*id, node, None));
        if node.kind == NodeKind::Folder {
            pins_inside(doc, index, *id, *id, 0, &shown, &row, &mut out);
        }
    }
    out
}

/// What changed in a document after a revision ([`SvalDocument::changes_since`]).
#[derive(uniffi::Record)]
#[cfg_attr(test, derive(Debug, PartialEq))]
pub struct DocChanges {
    /// The revision the document is at.
    pub revision: u64,
    /// Nodes added or changed since, of any kind.
    pub changed: Vec<String>,
    /// Nodes the document no longer holds.
    pub removed: Vec<String>,
    /// Whether a node was added or removed, or changed its parent, its order
    /// or its kind: the outline's rows may have moved, so the app reads it
    /// whole. Otherwise every row stays where it was and only the rows of
    /// `changed` differ.
    pub structural: bool,
}

/// One change of a document's nodes, under the revision it made.
struct Change {
    revision: u64,
    changed: Vec<String>,
    removed: Vec<String>,
    structural: bool,
}

/// How many changes a document remembers. An app that falls further
/// behind reads everything again.
const KEPT_CHANGES: usize = 64;

/// A document's revision and its latest changes, oldest first, each one
/// revision after the one before.
#[derive(Default)]
struct Revisions {
    revision: u64,
    log: VecDeque<Change>,
}

impl Revisions {
    fn note(&mut self, changed: Vec<String>, removed: Vec<String>, structural: bool) {
        self.revision += 1;
        self.log.push_back(Change {
            revision: self.revision,
            changed,
            removed,
            structural,
        });
        if self.log.len() > KEPT_CHANGES {
            self.log.pop_front();
        }
    }

    /// Moves on to a revision whose changes are unknown, so a read at any
    /// earlier one reads everything.
    fn lose(&mut self) {
        self.revision += 1;
        self.log.clear();
    }

    fn since(&self, revision: u64) -> Option<DocChanges> {
        let missing = match self.log.front() {
            Some(first) => revision + 1 < first.revision,
            None => revision != self.revision,
        };
        if revision > self.revision || missing {
            return None;
        }
        let mut changed = BTreeSet::new();
        let mut removed = BTreeSet::new();
        let mut structural = false;
        for change in self.log.iter().filter(|change| change.revision > revision) {
            changed.extend(change.changed.iter().cloned());
            removed.extend(change.removed.iter().cloned());
            structural |= change.structural;
        }
        Some(DocChanges {
            revision: self.revision,
            changed: changed.into_iter().collect(),
            removed: removed.into_iter().collect(),
            structural,
        })
    }
}

/// Whether going from `before` to `doc` by `changed` and `removed` moved
/// any row of the outline: a node added or removed, or one whose parent,
/// order or kind differs.
fn moves_rows(
    before: &BTreeMap<NodeId, crate::types::Node>,
    doc: &Document,
    changed: &[NodeId],
    removed: &[NodeId],
) -> bool {
    !removed.is_empty()
        || changed
            .iter()
            .any(|id| match (before.get(id), doc.nodes.get(id)) {
                (Some(was), Some(is)) => {
                    was.kind != is.kind
                        || was.placement.parent != is.placement.parent
                        || was.placement.order != is.placement.order
                }
                _ => true,
            })
}

fn id_strings(ids: &[NodeId]) -> Vec<String> {
    ids.iter().map(NodeId::to_string).collect()
}

/// The document a device holds, behind a lock because UniFFI objects are
/// shared across threads, what its passes remember of the files they read
/// ([`crate::sync::FileCopies`]), and its revisions. Every change to
/// the document's nodes comes through [`SvalDocument::apply_batch`] or
/// [`SvalDocument::sync`], each of which notes it under the document's lock,
/// so a reader that reads the revision first never takes older nodes for a
/// newer revision.
#[derive(uniffi::Object)]
pub struct SvalDocument(
    Mutex<Document>,
    Mutex<crate::sync::FileCopies>,
    Mutex<Revisions>,
);

impl SvalDocument {
    fn holding(doc: Document) -> Self {
        SvalDocument(
            Mutex::new(doc),
            Mutex::new(crate::host::host_copies()),
            Mutex::default(),
        )
    }

    fn revisions(&self) -> MutexGuard<'_, Revisions> {
        self.2
            .lock()
            .unwrap_or_else(|poisoned| poisoned.into_inner())
    }

    /// A caller that takes the document's lock too takes it first.
    fn copies(&self) -> MutexGuard<'_, crate::sync::FileCopies> {
        self.1
            .lock()
            .unwrap_or_else(|poisoned| poisoned.into_inner())
    }

    fn doc(&self) -> MutexGuard<'_, Document> {
        // A panic while the lock is held is a bug already reported by the
        // panic itself; the document is still the last one written.
        self.0
            .lock()
            .unwrap_or_else(|poisoned| poisoned.into_inner())
    }
}

#[uniffi::export]
impl SvalDocument {
    #[uniffi::constructor]
    pub fn new() -> Arc<Self> {
        Arc::new(SvalDocument::holding(Document::new()))
    }

    /// Every setting in a settings document, as a JSON object of key to
    /// value, `null` for one reset to its default (`Document::settings`).
    pub fn settings_json(&self) -> Result<String, EngineError> {
        serde_json::to_string(&self.doc().settings()).map_err(refused)
    }

    /// Every favorite, folder and separator of a favorites document, as the
    /// desktop's store reads them: a JSON array ordered by parent, then by
    /// place among siblings.
    pub fn favorites_json(&self) -> Result<String, EngineError> {
        favorites_json(&self.doc()).map_err(EngineError::from)
    }

    /// Every visit of a history week, as the desktop reads them: a JSON
    /// array of `{ id, url, title, visitedAt, transition, device,
    /// workspace }`, oldest first (history-sync spec §3).
    pub fn visits_json(&self) -> Result<String, EngineError> {
        visits_json(&self.doc()).map_err(EngineError::from)
    }

    /// Every note on the page `page` of a markup document, replies included,
    /// as a JSON array of `{ id, replyTo, order, annotation, offset,
    /// contentAt, placementAt }`, ordered by `replyTo` and then by order
    /// among siblings.
    pub fn markup_json(&self, page: String) -> Result<String, EngineError> {
        markup_json(&self.doc(), &page).map_err(EngineError::from)
    }

    /// Every page a markup document holds notes for, as a JSON array of
    /// `{ page, notes }`, `notes` counting a page's own notes, ordered by
    /// address.
    pub fn markup_pages_json(&self) -> Result<String, EngineError> {
        markup_pages_json(&self.doc()).map_err(EngineError::from)
    }

    /// Every week the history index lists, as `{ name, changedAt,
    /// changedBy }`, newest first.
    pub fn shards_json(&self) -> Result<String, EngineError> {
        shards_json(&self.doc()).map_err(EngineError::from)
    }

    /// The pins each Workspace in `workspaces` shows, by its id, in the
    /// row's order (pins spec §4, §7): each pinned favorite or folder whose
    /// scope holds the Workspace, or names no Workspace in `workspaces`,
    /// every Workspace the tree holds. A pinned folder is followed by every
    /// favorite inside it, depth first, each naming the folder. Separators
    /// and bookmarklets are left out.
    pub fn pins_all(&self, workspaces: Vec<String>) -> HashMap<String, Vec<PinRow>> {
        let doc = self.doc();
        let index = tree::ChildIndex::build(&doc);
        workspaces
            .iter()
            .map(|workspace| {
                (
                    workspace.clone(),
                    pins_of(&doc, &index, workspace, &workspaces),
                )
            })
            .collect()
    }

    /// Applies a batch of operations in `SvalDocumentOps.mjs`'s shape, all or
    /// none (`crate::ops::apply_batch`).
    pub fn apply_batch(
        &self,
        ops_json: String,
        device_id: Vec<u8>,
        now: f64,
    ) -> Result<(), EngineError> {
        let mut doc = self.doc();
        let before = doc.nodes.clone();
        apply_batch(&mut doc, &ops_json, &device_id, now).map_err(EngineError::from)?;
        let changed: Vec<NodeId> = doc
            .nodes
            .iter()
            .filter(|(id, node)| before.get(id) != Some(node))
            .map(|(id, _)| *id)
            .collect();
        let removed: Vec<NodeId> = before
            .keys()
            .filter(|id| !doc.nodes.contains_key(id))
            .copied()
            .collect();
        if !changed.is_empty() || !removed.is_empty() {
            let structural = moves_rows(&before, &doc, &changed, &removed);
            self.revisions()
                .note(id_strings(&changed), id_strings(&removed), structural);
        }
        Ok(())
    }

    /// One pass against one location: the app's own copy when `shared` is
    /// false, the shared folder when it is true (`crate::sync::Target`).
    /// `files` is every file the app read under [`sync_prefix`], this
    /// device's own included (`docs/host-contract.md` §1).
    ///
    /// `timer_now` is timer time, nil while the app has none,
    /// and `shared_folder` whether the app syncs through a shared folder,
    /// nil while it cannot tell. Pass both on every pass: a document that
    /// has moved to Loro trims its files by them
    /// ([`crate::sync::FileCopies::set_timer_now`]).
    #[expect(clippy::too_many_arguments)]
    pub fn sync(
        &self,
        key: Vec<u8>,
        device_id: Vec<u8>,
        workspace: String,
        files: Vec<PeerFile>,
        now: f64,
        shared: bool,
        timer_now: Option<f64>,
        shared_folder: Option<bool>,
    ) -> Result<SyncResult, EngineError> {
        let target = if shared {
            Target::Shared
        } else {
            Target::Profile
        };
        let files = files
            .into_iter()
            .map(|file| (file.path, file.bytes))
            .collect();
        let mut doc = self.doc();
        let mut copies = self.copies();
        give_trim_inputs(&mut copies, timer_now, shared_folder)?;
        let before = doc.nodes.clone();
        let ran = run_sync_to(
            &mut doc,
            &mut copies,
            &key,
            &device_id,
            &workspace,
            files,
            now,
            target,
            None,
        );
        let (report, write): (JsSyncReport, _) = match ran {
            Ok(ran) => ran,
            Err(failure) => {
                // A pass can fail after its merges changed the nodes.
                self.revisions().lose();
                return Err(failure.into());
            }
        };
        if !report.changed_ids.is_empty() || !report.removed_ids.is_empty() {
            let ids = |names: &[String]| -> Vec<NodeId> {
                names.iter().filter_map(|name| name.parse().ok()).collect()
            };
            let structural = moves_rows(
                &before,
                &doc,
                &ids(&report.changed_ids),
                &ids(&report.removed_ids),
            );
            self.revisions().note(
                report.changed_ids.clone(),
                report.removed_ids.clone(),
                structural,
            );
        }
        drop(doc);
        Ok(SyncResult {
            report_json: serde_json::to_string(&report).map_err(refused)?,
            write_path: write.as_ref().map(|(path, _)| path.clone()),
            write_bytes: write.map(|(_, bytes)| bytes),
        })
    }

    /// The revision the document's nodes are at, which every change to them
    /// moves on.
    pub fn revision(&self) -> u64 {
        let _doc = self.doc();
        self.revisions().revision
    }

    /// What changed after `revision`, or `None` when the document no longer
    /// remembers: read everything again.
    pub fn changes_since(&self, revision: u64) -> Option<DocChanges> {
        let _doc = self.doc();
        self.revisions().since(revision)
    }

    /// The rows [`SvalDocument::outline`] holds for `ids`, in the order
    /// given, each with the depth and parent the outline gives it. An id the
    /// outline does not show has no row.
    pub fn outline_rows(&self, ids: Vec<String>) -> Vec<OutlineRow> {
        let doc = self.doc();
        ids.iter()
            .filter_map(|id| id.parse::<NodeId>().ok())
            .filter_map(|id| {
                let node = doc.node(id)?;
                // Walked up to the root the outline starts from, through
                // the containers its walk descends into. A walk longer than
                // the document is a ring, which reaches no root.
                let mut at = node;
                for depth in 0..doc.nodes.len() {
                    let Some(parent) = at.placement.parent else {
                        return (at.kind == NodeKind::Workspace)
                            .then(|| outline_row(id, node, node.placement.parent, depth as u32));
                    };
                    at = doc.node(parent)?;
                    if !matches!(
                        at.kind,
                        NodeKind::Workspace | NodeKind::Group | NodeKind::Split
                    ) {
                        return None;
                    }
                }
                None
            })
            .collect()
    }

    /// Every workspace and what it holds, depth first in sibling order
    /// (`tree::children`). Workspaces come in their own order as roots.
    pub fn outline(&self) -> Vec<OutlineRow> {
        let doc = self.doc();
        let mut roots: Vec<_> = doc
            .workspaces()
            .filter(|(_, node)| node.placement.parent.is_none())
            .map(|(id, node)| (node.placement.order.clone(), *id))
            .collect();
        roots.sort();
        let index = tree::ChildIndex::build(&doc);
        let mut rows = Vec::new();
        for (_, id) in roots {
            push_rows(&doc, &index, id, None, 0, &mut rows);
        }
        rows
    }
}

fn push_rows(
    doc: &Document,
    index: &tree::ChildIndex,
    id: NodeId,
    parent: Option<NodeId>,
    depth: u32,
    rows: &mut Vec<OutlineRow>,
) {
    let Some(node) = doc.node(id) else {
        return;
    };
    rows.push(outline_row(id, node, parent, depth));
    if matches!(
        node.kind,
        NodeKind::Workspace | NodeKind::Group | NodeKind::Split
    ) {
        for child in index.children(id) {
            push_rows(doc, index, *child, Some(id), depth + 1, rows);
        }
    }
}

fn outline_row(
    id: NodeId,
    node: &crate::types::Node,
    parent: Option<NodeId>,
    depth: u32,
) -> OutlineRow {
    OutlineRow {
        id: id.to_string(),
        parent_id: parent.map(|parent| parent.to_string()),
        depth,
        kind: node.kind.clone(),
        name: node.content.name.clone(),
        url: node.content.url.clone(),
        icon: node.content.icon.clone(),
        local: node.content.local,
        emoji: node.appearance.emoji.clone(),
        label: node.appearance.label.clone(),
        // A preset's token as it is, and a custom colour, an object, as its
        // JSON, which the phone draws with the desktop's own colour maths.
        color: node.appearance.color.as_ref().map(|color| match color {
            serde_json::Value::String(token) => token.clone(),
            other => other.to_string(),
        }),
        transparency: node.appearance.transparency,
        pinned: node.lifecycle.pinned,
        agent: node.agent.as_ref().map(|mark| mark.label.clone()),
        agent_device: node
            .agent
            .as_ref()
            .map(|mark| mark.device.as_bytes().to_vec()),
        device: node
            .device_home
            .as_ref()
            .map(|mark| mark.device.as_bytes().to_vec()),
        isolated: node.lifecycle.isolated,
        shares: node.content.shares.clone(),
        back: trail_steps(node, |trail| &trail.back),
        forward: trail_steps(node, |trail| &trail.forward),
        source: node.source.as_ref().map(|source| FeedSource {
            service: source.service.clone(),
            host: source.host.clone(),
            query: source.query.clone(),
            every_minutes: source.every_minutes,
            hide_read: source.hide_read,
        }),
    }
}

fn trail_steps(
    node: &crate::types::Node,
    list: impl Fn(&crate::types::Trail) -> &Vec<crate::types::Step>,
) -> Vec<TrailStep> {
    node.content
        .current_trail()
        .map(|trail| {
            list(trail)
                .iter()
                .map(|step| TrailStep {
                    url: step.url.clone(),
                    name: step.name.clone(),
                })
                .collect()
        })
        .unwrap_or_default()
}

/// What a computer announces beside `nonce`, 16 random bytes, on a local
/// network ([`Key::announcement`]).
#[uniffi::export]
pub fn direct_announcement(key: Vec<u8>, nonce: Vec<u8>) -> Result<Vec<u8>, EngineError> {
    let key = Key::from_bytes(&key).map_err(refused)?;
    let nonce: &[u8; 16] = nonce.as_slice().try_into().map_err(|_| {
        let message = format!("a nonce is 16 bytes, got {}", nonce.len());
        refused(Invalid::new(Reason::BadNonce, message))
    })?;
    Ok(key.announcement(nonce).to_vec())
}

/// One connection to another of the user's devices ([`Connection`]), which
/// syncs one document. `now` is a count of milliseconds that only goes
/// forward, and an error means the connection is over
/// (`docs/host-contract.md` §13).
#[derive(uniffi::Object)]
pub struct DirectConnection {
    connection: Mutex<Connection>,
    key: Key,
    document: String,
}

impl DirectConnection {
    fn connection(&self) -> MutexGuard<'_, Connection> {
        self.connection
            .lock()
            .unwrap_or_else(|poisoned| poisoned.into_inner())
    }
}

#[uniffi::export]
impl DirectConnection {
    /// The end of a connection this device opened, when `starts`, or
    /// accepted, syncing the document named `document`.
    #[uniffi::constructor]
    pub fn new(
        key: Vec<u8>,
        device_id: Vec<u8>,
        document: String,
        starts: bool,
        now: u64,
    ) -> Result<Arc<Self>, EngineError> {
        let key = Key::from_bytes(&key).map_err(refused)?;
        let device = parse_device_id(&device_id).map_err(refused)?;
        let connection = Connection::new(&key, device, starts, now).map_err(refused)?;
        Ok(Arc::new(DirectConnection {
            connection: Mutex::new(connection),
            key,
            document,
        }))
    }

    /// Takes in bytes from the other end, and answers whether changes wait
    /// for `document`'s next profile pass.
    pub fn receive(
        &self,
        bytes: Vec<u8>,
        document: &SvalDocument,
        now: u64,
    ) -> Result<bool, EngineError> {
        let mut copies = document.copies();
        let mut held = [(self.document.as_str(), &mut *copies)];
        let events = self
            .connection()
            .receive(&self.key, &bytes, &mut held, now)
            .map_err(refused)?;
        Ok(events
            .iter()
            .any(|event| matches!(event, Event::Changed(_))))
    }

    /// Queues what the other end lacks, and ends a connection whose other
    /// end is late or gone. Call it after [`DirectConnection::receive`],
    /// after each profile pass and every few seconds.
    pub fn advance(&self, document: &SvalDocument, now: u64) -> Result<(), EngineError> {
        let mut copies = document.copies();
        let mut connection = self.connection();
        connection.tick(now).map_err(refused)?;
        let held = [(self.document.as_str(), &mut *copies)];
        connection.advance(&self.key, &held).map_err(refused)
    }

    /// Sends where a tab is being read, as JSON (`docs/host-contract.md`
    /// §13), and answers whether it waits for the next `advance`.
    pub fn place(&self, place: String, now: u64) -> Result<bool, EngineError> {
        let place = serde_json::from_str(&place)
            .map_err(|err| refused(Failure::coded("invalid_place", err.to_string())))?;
        self.connection().place(place, now).map_err(refused)
    }

    /// The places the other end sent since this was last called, as a JSON
    /// array.
    pub fn take_places(&self) -> String {
        serde_json::to_string(&self.connection().take_places()).unwrap_or_else(|_| "[]".into())
    }

    /// The bytes to send, which this hands over.
    pub fn take_output(&self) -> Vec<u8> {
        self.connection().take_output()
    }

    /// The device at the other end as lowercase hex, once it has proved that
    /// it holds the key.
    pub fn other(&self) -> Option<String> {
        self.connection().other().map(|device| device.to_string())
    }
}

/// The directory in the shared folder that holds every file Sval keeps there
/// (`crate::store::TOP_DIR`).
#[uniffi::export]
pub fn top_dir_name() -> String {
    crate::store::TOP_DIR.to_owned()
}

/// Whether a folder named `name`, picked as the shared folder, is Sval's own
/// directory in it (`crate::store::is_top_dir_name`).
#[uniffi::export]
pub fn is_top_dir_name(name: String) -> bool {
    crate::store::is_top_dir_name(&name)
}

/// The shared folder a pick of the `/`-separated `path` names
/// (`crate::store::shared_root_of`).
#[uniffi::export]
pub fn shared_root_of(path: String) -> String {
    crate::store::shared_root_of(&path)
}

/// The one directory whose files a pass reads (`crate::wasm::sync_prefix`).
#[uniffi::export]
pub fn sync_prefix(key: Vec<u8>, workspace: String) -> Result<String, EngineError> {
    let key = Key::from_bytes(&key).map_err(refused)?;
    Ok(crate::store::workspace_dir(&key, &workspace))
}

/// Whether `path` is a device's `.json`, `.loro` or `.premigration` file in
/// [`sync_prefix`]'s directory.
#[uniffi::export]
pub fn is_device_file(key: Vec<u8>, workspace: String, path: String) -> Result<bool, EngineError> {
    let key = Key::from_bytes(&key).map_err(refused)?;
    Ok(crate::store::is_document_file(
        &crate::store::workspace_dir(&key, &workspace),
        &path,
    ))
}

/// This device's own file within [`sync_prefix`]'s directory.
#[uniffi::export]
pub fn device_path(
    key: Vec<u8>,
    workspace: String,
    device_id: Vec<u8>,
) -> Result<String, EngineError> {
    own_device_path(&key, &workspace, &device_id).map_err(EngineError::from)
}

/// This device's `.loro` file within [`sync_prefix`]'s directory, which a
/// document that has moved to Loro keeps in place of its own `.json` file.
#[uniffi::export]
pub fn loro_path(
    key: Vec<u8>,
    workspace: String,
    device_id: Vec<u8>,
) -> Result<String, EngineError> {
    crate::host::own_loro_path(&key, &workspace, &device_id).map_err(EngineError::from)
}

/// One file a restore writes back: `from`'s bytes, written at `to`.
#[derive(Debug, Clone, PartialEq, Eq, uniffi::Record)]
pub struct RestoreCopy {
    pub from: String,
    pub to: String,
}

/// What puts this device's document back as it was before it moved to Loro
/// in one store (`crate::store::restore_plan`): the app writes every copy in
/// `restore`, removes each of `copies`, then each of `remove`.
#[derive(Debug, Clone, PartialEq, Eq, uniffi::Record)]
pub struct RestorePaths {
    pub restore: Vec<RestoreCopy>,
    pub copies: Vec<String>,
    pub remove: Vec<String>,
}

/// [`RestorePaths`] for this device's document in `dir`, a document
/// directory under a store's `sval/ws/` that lists `listed`.
#[uniffi::export]
pub fn restore_paths(
    dir: String,
    device_id: Vec<u8>,
    listed: Vec<String>,
) -> Result<RestorePaths, EngineError> {
    let plan =
        crate::host::own_restore_plan(&dir, &device_id, &listed).map_err(EngineError::from)?;
    Ok(RestorePaths {
        restore: plan
            .restore
            .into_iter()
            .map(|(from, to)| RestoreCopy { from, to })
            .collect(),
        copies: plan.copies,
        remove: plan.remove,
    })
}

/// The sync key a pairing offer holds, given the code the other device shows
/// (`crate::pairing::open`). The app passes what the user typed. A desktop
/// seals its offer under the grouped form it shows (`generatePairingCode`),
/// so the typed code is normalized and grouped the same way before it is
/// tried.
#[uniffi::export]
pub fn open_pairing(bytes: Vec<u8>, code: String) -> Result<Vec<u8>, EngineError> {
    let code = crate::pairing::normalize_code(&code)
        .and_then(|code| crate::host::group_code_for_display(&code))
        .ok_or_else(|| EngineError::Refused {
            code: "bad_pairing_code".to_owned(),
            reason: None,
            message: "not a pairing code".to_owned(),
        })?;
    let key = crate::pairing::open(&bytes, &code).map_err(refused)?;
    Ok(key.to_bytes().to_vec())
}

/// A fresh pairing code, grouped as a device shows it
/// (`generatePairingCode`), for this device to offer its sync key under.
#[uniffi::export]
pub fn generate_pairing_code() -> Result<String, EngineError> {
    let code = crate::pairing::generate_code().map_err(refused)?;
    crate::host::group_code_for_display(&code).ok_or_else(|| EngineError::Refused {
        code: "internal_error".to_owned(),
        reason: None,
        message: "a generated pairing code had the wrong shape".to_owned(),
    })
}

/// `key` sealed under `code`, the code exactly as
/// [`generate_pairing_code`] gave it, until `now + ttl_ms` (`sealPairing`):
/// the offer another device opens with [`open_pairing`].
#[uniffi::export]
pub fn seal_pairing(
    key: Vec<u8>,
    code: String,
    now: f64,
    ttl_ms: f64,
) -> Result<Vec<u8>, EngineError> {
    crate::host::seal_pairing_core(&key, &code, now, ttl_ms).map_err(EngineError::from)
}

/// When a pairing offer expires, read without the code.
#[uniffi::export]
pub fn pairing_expires_at(bytes: Vec<u8>) -> Result<f64, EngineError> {
    let expires_at = crate::pairing::expires_at(&bytes).map_err(refused)?;
    Ok(expires_at as f64)
}

/// A Kagi Privacy Pass token request: the issuance POST body and the client
/// state [`kagi_token_finalize`] needs (`crate::privacy_pass`).
#[derive(uniffi::Record)]
pub struct KagiTokenRequest {
    pub body: String,
    pub state: String,
}

/// A request for `count` Kagi Privacy Pass tokens under the challenge in
/// `www_authenticate` ([`crate::privacy_pass::token_request`]).
#[uniffi::export]
pub fn kagi_token_request(
    www_authenticate: String,
    count: u16,
) -> Result<KagiTokenRequest, EngineError> {
    let request = crate::privacy_pass::token_request(&www_authenticate, count).map_err(refused)?;
    Ok(KagiTokenRequest {
        body: request.body,
        state: request.state,
    })
}

/// The tokens in Kagi's answer to a [`kagi_token_request`]
/// ([`crate::privacy_pass::finalize`]).
#[uniffi::export]
pub fn kagi_token_finalize(state: String, response: String) -> Result<Vec<String>, EngineError> {
    crate::privacy_pass::finalize(&state, &response).map_err(refused)
}

#[cfg(test)]
mod tests {
    use super::*;

    const KEY: [u8; 32] = [7; 32];
    const PHONE: [u8; 16] = [1; 16];
    const DESKTOP: [u8; 16] = [2; 16];
    const WORKSPACE: &str = "11111111-1111-4111-8111-111111111111";
    const GROUP: &str = "22222222-2222-4222-8222-222222222222";
    const TAB: &str = "33333333-3333-4333-8333-333333333333";

    #[test]
    fn every_document_the_app_holds_moves_to_loro() {
        let doc = SvalDocument::new();
        assert!(doc.1.lock().unwrap().moves_to_loro);
    }

    #[test]
    fn the_app_is_told_what_restoring_from_before_the_update_writes_and_removes() {
        let loro = loro_path(KEY.to_vec(), "workspaces".into(), PHONE.to_vec()).unwrap();
        let json = device_path(KEY.to_vec(), "workspaces".into(), PHONE.to_vec()).unwrap();
        let dir = sync_prefix(KEY.to_vec(), "workspaces".into()).unwrap();
        let backup = json.replace(".json", ".premigration");
        let listed = vec![format!("{loro}.bak"), loro.clone(), backup.clone()];
        assert_eq!(
            restore_paths(dir.clone(), PHONE.to_vec(), listed).unwrap(),
            RestorePaths {
                restore: vec![RestoreCopy {
                    from: backup,
                    to: json.clone()
                }],
                copies: vec![format!("{loro}.bak")],
                remove: vec![loro],
            }
        );
        assert!(restore_paths(dir, vec![1; 3], vec![]).is_err());
    }

    #[test]
    fn a_phone_and_a_computer_sync_over_a_direct_connection() {
        let devices = [PHONE, DESKTOP];
        let docs = [SvalDocument::new(), SvalDocument::new()];
        let mut files = [Vec::new(), Vec::new()];
        let pass = |at: usize, files: &mut Vec<PeerFile>, now| {
            let (key, device) = (KEY.to_vec(), devices[at].to_vec());
            let own = files.clone();
            let ran = docs[at]
                .sync(key, device, "ws".into(), own, now, false, None, None)
                .unwrap();
            if let (Some(path), Some(bytes)) = (ran.write_path, ran.write_bytes) {
                *files = vec![PeerFile { path, bytes }];
            }
        };
        for (at, own) in files.iter_mut().enumerate() {
            pass(at, own, 1.0);
        }
        let ends = [0, 1].map(|at| {
            let device = devices[at].to_vec();
            DirectConnection::new(KEY.to_vec(), device, "ws".into(), at == 0, 0).unwrap()
        });
        let op = format!(r#"[{{"kind":"addWorkspace","id":"{WORKSPACE}","name":"Home"}}]"#);
        docs[1].apply_batch(op, DESKTOP.to_vec(), 2.0).unwrap();
        pass(1, &mut files[1], 3.0);
        for _ in 0..6 {
            for from in [0, 1] {
                let to = 1 - from;
                ends[from].advance(&docs[from], 0).unwrap();
                let bytes = ends[from].take_output();
                if ends[to].receive(bytes, &docs[to], 0).unwrap() {
                    pass(to, &mut files[to], 4.0);
                }
            }
        }
        assert_eq!(ends[0].other(), Some("02".repeat(16)));
        assert_eq!(docs[0].outline().len(), 1, "the Workspace crossed");

        let place = r#"{"tab":"t","url":"https://example.com/","at":0.5,"age":7}"#;
        assert!(!ends[0].place(place.into(), 0).unwrap());
        let bytes = ends[0].take_output();
        ends[1].receive(bytes, &docs[1], 0).unwrap();
        let taken: serde_json::Value = serde_json::from_str(&ends[1].take_places()).unwrap();
        assert_eq!(taken[0]["at"], 0.5);
        assert_eq!(taken[0]["age"], 7);
        assert_eq!(ends[1].take_places(), "[]");
        assert!(ends[0].place("{}".into(), 0).is_err());

        let late = ends[0].advance(&docs[0], 1_000_000);
        assert!(late.is_ok(), "a quiet end is asked first");
        let EngineError::Refused { code, .. } = ends[0].advance(&docs[0], 2_000_000).unwrap_err();
        assert_eq!(code, "direct_silent");
    }

    #[test]
    fn an_announcement_is_checked_under_the_sync_key() {
        let tag = direct_announcement(KEY.to_vec(), vec![1; 16]).unwrap();
        assert_eq!(tag.len(), 16);
        assert_ne!(tag, direct_announcement(vec![8; 32], vec![1; 16]).unwrap());
        assert!(direct_announcement(KEY.to_vec(), vec![1; 15]).is_err());
    }

    /// [`SvalDocument::outline`] read through [`tree::children`], a scan of
    /// every node for each parent: what the index's reads must equal.
    fn outline_by_scan(doc: &Document) -> Vec<OutlineRow> {
        fn push(
            doc: &Document,
            id: NodeId,
            parent: Option<NodeId>,
            depth: u32,
            rows: &mut Vec<OutlineRow>,
        ) {
            let Some(node) = doc.node(id) else {
                return;
            };
            rows.push(outline_row(id, node, parent, depth));
            if matches!(
                node.kind,
                NodeKind::Workspace | NodeKind::Group | NodeKind::Split
            ) {
                for child in tree::children(doc, id) {
                    push(doc, child, Some(id), depth + 1, rows);
                }
            }
        }
        let mut roots: Vec<_> = doc
            .workspaces()
            .filter(|(_, node)| node.placement.parent.is_none())
            .map(|(id, node)| (node.placement.order.clone(), *id))
            .collect();
        roots.sort();
        let mut rows = Vec::new();
        for (_, id) in roots {
            push(doc, id, None, 0, &mut rows);
        }
        rows
    }

    proptest::proptest! {
        #[test]
        fn the_outline_reads_the_tree_as_the_scan_does(seed in proptest::num::u64::ANY, count in 1usize..60) {
            let doc = crate::types::test_support::random_tree(seed, count);
            let scanned = outline_by_scan(&doc);
            proptest::prop_assert_eq!(SvalDocument::holding(doc).outline(), scanned);
        }
    }

    /// One Workspace's pins as the app read them, a call per Workspace,
    /// each scanning every node for each folder's children: what
    /// [`SvalDocument::pins_all`] must equal.
    fn pins_by_scan(doc: &Document, workspace: &String, workspaces: &[String]) -> Vec<PinRow> {
        fn inside(
            doc: &Document,
            folder: NodeId,
            top: NodeId,
            depth: usize,
            out: &mut Vec<PinRow>,
        ) {
            if depth >= 32 {
                return;
            }
            let mut children: Vec<_> = doc
                .nodes
                .iter()
                .filter(|(_, n)| n.placement.parent == Some(folder) && shown(n))
                .collect();
            children.sort_by(|(a_id, a), (b_id, b)| {
                (&a.placement.order, a_id).cmp(&(&b.placement.order, b_id))
            });
            for (id, node) in children {
                if node.kind == NodeKind::Folder {
                    inside(doc, *id, top, depth + 1, out);
                } else {
                    out.push(row(*id, node, Some(top)));
                }
            }
        }
        fn shown(node: &crate::types::Node) -> bool {
            match node.kind {
                NodeKind::Folder => true,
                NodeKind::Favorite => node.content.url.as_deref().is_some_and(|url| {
                    !url.trim_start()
                        .to_ascii_lowercase()
                        .starts_with("javascript:")
                }),
                _ => false,
            }
        }
        fn row(id: NodeId, node: &crate::types::Node, folder: Option<NodeId>) -> PinRow {
            PinRow {
                id: id.to_string(),
                guid: node.content.guid.clone().unwrap_or_default(),
                kind: if node.kind == NodeKind::Folder {
                    "folder"
                } else {
                    "favorite"
                }
                .into(),
                name: node.content.name.clone(),
                url: node.content.url.clone(),
                local: node.content.local,
                folder: folder.map(|f| f.to_string()),
                scope: folder
                    .is_none()
                    .then(|| {
                        node.lifecycle
                            .pin_scope
                            .as_ref()
                            .map(|s| s.iter().cloned().collect())
                    })
                    .flatten(),
            }
        }
        let root = crate::types::favorite_id(crate::types::PINS_GUID);
        let mut slots: Vec<_> = doc
            .nodes
            .iter()
            .filter(|(_, n)| n.placement.parent == Some(root) && shown(n))
            .filter(|(_, n)| {
                let live: Vec<_> = n
                    .lifecycle
                    .pin_scope
                    .iter()
                    .flatten()
                    .filter(|id| workspaces.contains(id))
                    .collect();
                live.is_empty() || live.contains(&workspace)
            })
            .collect();
        slots.sort_by(|(a_id, a), (b_id, b)| {
            (&a.placement.order, a_id).cmp(&(&b.placement.order, b_id))
        });
        let mut out = Vec::new();
        for (id, node) in slots {
            out.push(row(*id, node, None));
            if node.kind == NodeKind::Folder {
                inside(doc, *id, *id, 0, &mut out);
            }
        }
        out
    }

    /// A favorites document drawn from `seed`: [`crate::types::test_support::random_tree`]'s
    /// shapes over favorites, folders and separators, under the pins root
    /// or elsewhere, some scoped to Workspaces in or out of `workspaces`,
    /// some bookmarklets.
    fn random_favorites(seed: u64, count: usize, workspaces: &[String]) -> Document {
        let mut doc = crate::types::test_support::random_tree(seed, count);
        let root = crate::types::favorite_id(crate::types::PINS_GUID);
        let template = doc.nodes.values().next().unwrap().clone();
        let mut state = seed ^ 0x5DEE_CE66;
        let mut rand = move || {
            state = state
                .wrapping_mul(6364136223846793005)
                .wrapping_add(1442695040888963407);
            (state >> 33) as usize
        };
        for node in doc.nodes.values_mut() {
            node.kind = match rand() % 4 {
                0 => NodeKind::Folder,
                1 => NodeKind::Separator,
                _ => NodeKind::Favorite,
            };
            if rand() % 2 == 0 {
                node.placement.parent = Some(root);
            }
            if rand() % 5 == 0 {
                node.content.url = Some(" JavaScript:void(0)".into());
            }
            node.content.guid = Some(format!("guid{}", rand() % 9));
            node.lifecycle.pin_scope = match rand() % 3 {
                0 => None,
                1 => Some(
                    workspaces
                        .iter()
                        .filter(|_| rand() % 2 == 0)
                        .cloned()
                        .collect(),
                ),
                _ => Some(["elsewhere".to_string()].into_iter().collect()),
            };
        }
        let mut pins_root = template;
        pins_root.kind = NodeKind::Folder;
        pins_root.placement.parent = None;
        doc.nodes.insert(root, pins_root);
        doc
    }

    proptest::proptest! {
        #[test]
        fn pins_all_lists_what_a_call_per_workspace_lists(seed in proptest::num::u64::ANY, count in 1usize..60) {
            let workspaces: Vec<String> = ["work", "home", "news"].map(String::from).to_vec();
            let doc = random_favorites(seed, count, &workspaces);
            let all = SvalDocument::holding(doc.clone()).pins_all(workspaces.clone());
            proptest::prop_assert_eq!(all.len(), workspaces.len());
            for workspace in &workspaces {
                proptest::prop_assert_eq!(&all[workspace], &pins_by_scan(&doc, workspace, &workspaces));
            }
        }
    }

    /// Every answer each read export gives, to compare two reads of one
    /// revision byte for byte.
    fn every_read(doc: &SvalDocument) -> String {
        let outline = doc.outline();
        let ids = outline.iter().map(|row| row.id.clone()).collect();
        let pins: BTreeMap<_, _> = doc
            .pins_all(vec!["w1".into(), "w2".into()])
            .into_iter()
            .collect();
        format!(
            "{:?}\n{:?}\n{:?}\n{:?}\n{:?}\n{:?}\n{:?}",
            doc.settings_json().unwrap(),
            doc.favorites_json().unwrap(),
            doc.visits_json().unwrap(),
            doc.shards_json().unwrap(),
            outline,
            doc.outline_rows(ids),
            pins,
        )
    }

    /// Node `n` of the pool [`random_batch`] draws from.
    fn pool_id(n: usize) -> String {
        format!("00000000-0000-4000-8000-{n:012}")
    }

    /// The tree [`random_batch`] starts from: Workspaces 1 and 2, groups 3
    /// and 4 in 1, and tabs 5 to 10 spread over them.
    fn pool_tree() -> String {
        let mut ops = vec![
            format!(
                r#"{{"kind":"addWorkspace","name":"One","id":"{}"}}"#,
                pool_id(1)
            ),
            format!(
                r#"{{"kind":"addWorkspace","name":"Two","id":"{}"}}"#,
                pool_id(2)
            ),
        ];
        for group in [3, 4] {
            ops.push(format!(
                r#"{{"kind":"addGroup","parent":"{}","name":"G{group}","id":"{}"}}"#,
                pool_id(1),
                pool_id(group)
            ));
        }
        for tab in 5..=10 {
            ops.push(format!(
                r#"{{"kind":"addTab","parent":"{}","name":"T{tab}","url":"https://{tab}.example/","id":"{}"}}"#,
                pool_id(1 + tab % 4),
                pool_id(tab)
            ));
        }
        format!("[{}]", ops.join(","))
    }

    /// A batch of one to three operations drawn by `rand` over the pool's
    /// ids, so they meet each other's nodes, and are sometimes refused.
    fn random_batch(rand: &mut impl FnMut() -> usize) -> String {
        let id = |n: usize| pool_id(n % 14 + 1);
        let container = |n: usize| pool_id(n % 4 + 1);
        let ops: Vec<String> = (0..1 + rand() % 3)
            .map(|_| {
                let (a, b) = (rand(), rand());
                match rand() % 14 {
                    0 => format!(r#"{{"kind":"addWorkspace","name":"W{a}","id":"{}"}}"#, id(a)),
                    1 => format!(
                        r#"{{"kind":"addGroup","parent":"{}","name":"G{a}","id":"{}"}}"#,
                        container(b),
                        id(a)
                    ),
                    2 | 3 => format!(
                        r#"{{"kind":"addTab","parent":"{}","name":"T{a}","url":"https://{a}.example/","id":"{}"}}"#,
                        container(b),
                        id(a)
                    ),
                    4..=6 => format!(r#"{{"kind":"rename","id":"{}","name":"R{}"}}"#, id(a), b % 5),
                    7 | 8 => format!(r#"{{"kind":"setLabel","id":"{}","label":"L{}"}}"#, id(a), b % 5),
                    9 => format!(
                        r#"{{"kind":"setAppearance","id":"{}","color":"blue","emoji":"e{}"}}"#,
                        id(a),
                        b % 3
                    ),
                    10 => format!(r#"{{"kind":"remove","id":"{}"}}"#, id(a)),
                    11 => format!(
                        r#"{{"kind":"moveNode","id":"{}","newParent":"{}"}}"#,
                        id(a),
                        container(b)
                    ),
                    _ => format!(
                        r#"{{"kind":"setSetting","key":"k{}","valueJson":"{b}"}}"#,
                        a % 3
                    ),
                }
            })
            .collect();
        format!("[{}]", ops.join(","))
    }

    proptest::proptest! {
        #![proptest_config(proptest::prelude::ProptestConfig::with_cases(32))]

        /// A phone that edits, merges a desktop's edits and passes its own
        /// copy, read the way the app reads it: whole when the document no
        /// longer remembers or a row moved, row by row otherwise, catching
        /// up after a random number of steps. After each catch-up the rows
        /// equal a whole read, and a step that leaves the revision where it
        /// was leaves every read the same.
        #[test]
        fn rows_kept_from_the_changes_equal_a_whole_read(seed in proptest::num::u64::ANY) {
            use std::collections::BTreeMap;
            let mut state = seed;
            let mut rand = move || {
                state = state
                    .wrapping_mul(6364136223846793005)
                    .wrapping_add(1442695040888963407);
                (state >> 33) as usize
            };
            let mut folder: BTreeMap<String, Vec<u8>> = BTreeMap::new();
            let mut own: BTreeMap<String, Vec<u8>> = BTreeMap::new();
            let pass = |doc: &SvalDocument, device: &[u8], store: &mut BTreeMap<String, Vec<u8>>, key: &[u8], shared: bool, now: f64| {
                let files = store
                    .iter()
                    .map(|(path, bytes)| PeerFile { path: path.clone(), bytes: bytes.clone() })
                    .collect();
                let result = doc
                    .sync(key.to_vec(), device.to_vec(), "workspaces".into(), files, now, shared, None, None)
                    .unwrap();
                if let (Some(path), Some(bytes)) = (result.write_path, result.write_bytes) {
                    store.insert(path, bytes);
                }
            };
            let (phone, desktop) = (SvalDocument::new(), SvalDocument::new());
            desktop.apply_batch(pool_tree(), DESKTOP.to_vec(), 500.0).unwrap();
            pass(&desktop, &DESKTOP, &mut folder, &KEY, true, 600.0);
            let mut mirror = phone.outline();
            let mut held = phone.revision();
            // Catching up after every step, every few, or rarely enough
            // that the document forgets the revision held.
            let gap = [1, 4, 1_000][rand() % 3];
            let mut now = 1_000.0;
            for step in 0..500 {
                now += 1_000.0;
                let (revision, reads) = (phone.revision(), every_read(&phone));
                match rand() % 6 {
                    0 | 1 => {
                        let _ = phone.apply_batch(random_batch(&mut rand), PHONE.to_vec(), now);
                    }
                    2 => {
                        let _ = desktop.apply_batch(random_batch(&mut rand), DESKTOP.to_vec(), now);
                        pass(&desktop, &DESKTOP, &mut folder, &KEY, true, now + 1.0);
                    }
                    3 => pass(&phone, &PHONE, &mut folder, &KEY, true, now),
                    4 => pass(&phone, &PHONE, &mut own, &[9; 32], false, now),
                    _ => pass(&desktop, &DESKTOP, &mut folder, &KEY, true, now),
                }
                if phone.revision() == revision {
                    proptest::prop_assert_eq!(every_read(&phone), reads);
                }
                if rand() % gap != 0 && step != 499 {
                    continue;
                }
                match phone.changes_since(held) {
                    Some(changes) if !changes.structural => {
                        proptest::prop_assert_eq!(changes.revision, phone.revision());
                        proptest::prop_assert!(changes.removed.is_empty());
                        let ids = |rows: &[OutlineRow]| -> Vec<String> {
                            rows.iter().map(|row| row.id.clone()).collect()
                        };
                        proptest::prop_assert_eq!(ids(&mirror), ids(&phone.outline()));
                        for row in phone.outline_rows(changes.changed) {
                            let at = mirror.iter().position(|kept| kept.id == row.id);
                            proptest::prop_assert!(at.is_some(), "a row a content change named was not shown");
                            mirror[at.unwrap()] = row;
                        }
                    }
                    _ => mirror = phone.outline(),
                }
                held = phone.revision();
                proptest::prop_assert_eq!(&mirror, &phone.outline());
            }
        }
    }

    /// A peer that moves a group under a node of a kind a newer build wrote
    /// takes the group's tab out of the outline though the tab itself is
    /// unchanged, and the change is structural. Moved under a tab, the
    /// group is repaired back into the Workspace, which is structural too.
    #[test]
    fn a_group_moved_out_of_reach_is_a_structural_change() {
        const X: &str = "55555555-5555-4555-8555-555555555555";
        const BOARD: &str = "66666666-6666-4666-8666-666666666666";
        for (parent, unknown) in [(X, false), (BOARD, true)] {
            let desktop = SvalDocument::new();
            let ops = format!(
                r#"[{{"kind":"addWorkspace","name":"Work","id":"{WORKSPACE}"}},
                   {{"kind":"addGroup","parent":"{WORKSPACE}","name":"Docs","id":"{GROUP}"}},
                   {{"kind":"addTab","parent":"{GROUP}","name":"Example","url":"https://example.com/","id":"{TAB}"}},
                   {{"kind":"addTab","parent":"{WORKSPACE}","name":"Other","url":"https://other.example/","id":"{X}"}}]"#
            );
            desktop.apply_batch(ops, DESKTOP.to_vec(), 1_000.0).unwrap();
            if unknown {
                let mut doc = desktop.doc();
                let ws = WORKSPACE.parse().unwrap();
                let mut node = doc.nodes[&ws].clone();
                node.kind = NodeKind::Unknown("board".into());
                node.placement.parent = Some(ws);
                doc.nodes.insert(BOARD.parse().unwrap(), node);
            }
            let publish = |desktop: &SvalDocument, now: f64| {
                let result = desktop
                    .sync(
                        KEY.to_vec(),
                        DESKTOP.to_vec(),
                        "workspaces".into(),
                        vec![],
                        now,
                        true,
                        None,
                        None,
                    )
                    .unwrap();
                PeerFile {
                    path: result.write_path.unwrap(),
                    bytes: result.write_bytes.unwrap(),
                }
            };
            let first = publish(&desktop, 2_000.0);
            let phone = SvalDocument::new();
            phone
                .sync(
                    KEY.to_vec(),
                    PHONE.to_vec(),
                    "workspaces".into(),
                    vec![first],
                    3_000.0,
                    true,
                    None,
                    None,
                )
                .unwrap();
            assert!(phone.outline().iter().any(|row| row.id == TAB));
            let held = phone.revision();
            {
                let mut doc = desktop.doc();
                let group = doc.node_mut(GROUP.parse().unwrap()).unwrap();
                group.placement.parent = Some(parent.parse().unwrap());
                group.placement_at = 4_000;
                group.placement_by = Some(crate::store::DeviceId::from_bytes(DESKTOP));
            }
            let moved = publish(&desktop, 5_000.0);
            phone
                .sync(
                    KEY.to_vec(),
                    PHONE.to_vec(),
                    "workspaces".into(),
                    vec![moved],
                    6_000.0,
                    true,
                    None,
                    None,
                )
                .unwrap();
            let changes = phone.changes_since(held).unwrap();
            assert_eq!(changes.changed, [GROUP], "the tab itself is unchanged");
            assert!(changes.structural);
            let shown = phone.outline().iter().any(|row| row.id == TAB);
            assert_eq!(shown, !unknown);
        }
    }

    #[test]
    fn a_document_reads_whole_once_it_forgets_a_revision() {
        let phone = SvalDocument::new();
        let start = phone.revision();
        phone
            .apply_batch(
                format!(r#"[{{"kind":"addWorkspace","name":"Work","id":"{WORKSPACE}"}}]"#),
                PHONE.to_vec(),
                1_000.0,
            )
            .unwrap();
        let added = phone.revision();
        for n in 0..KEPT_CHANGES {
            phone
                .apply_batch(
                    format!(r#"[{{"kind":"rename","id":"{WORKSPACE}","name":"W{n}"}}]"#),
                    PHONE.to_vec(),
                    2_000.0 + n as f64,
                )
                .unwrap();
        }
        assert_eq!(phone.revision(), start + 1 + KEPT_CHANGES as u64);
        assert_eq!(phone.changes_since(start), None, "the add fell out");
        let renames = phone.changes_since(added).unwrap();
        assert_eq!(renames.changed, [WORKSPACE]);
        assert!(!renames.structural);
        assert_eq!(
            phone.changes_since(phone.revision()).unwrap().changed,
            Vec::<String>::new()
        );
        assert_eq!(phone.changes_since(phone.revision() + 1), None);
    }

    #[test]
    fn a_pass_hands_the_trim_its_timer_now_and_folder() {
        let doc = SvalDocument::new();
        let copies = |doc: &SvalDocument| {
            let held = doc.1.lock().unwrap();
            (held.timer_now, held.shared_folder)
        };
        let pass = |timer_now, shared_folder| {
            doc.sync(
                KEY.to_vec(),
                PHONE.to_vec(),
                "workspaces".into(),
                Vec::new(),
                1_000.0,
                false,
                timer_now,
                shared_folder,
            )
        };
        pass(Some(5_000.0), Some(true)).unwrap();
        assert_eq!(copies(&doc), (Some(5_000), Some(true)));
        pass(None, Some(false)).unwrap();
        assert_eq!(
            copies(&doc),
            (None, Some(false)),
            "a time taken away is gone"
        );
        pass(Some(6_000.0), None).unwrap();
        assert_eq!(copies(&doc), (Some(6_000), None));
        assert!(pass(Some(f64::NAN), Some(true)).is_err());
        assert_eq!(
            copies(&doc),
            (Some(6_000), None),
            "a refused time changes nothing"
        );
    }

    #[test]
    fn a_rename_is_a_change_of_content_and_a_move_is_structural() {
        let phone = SvalDocument::new();
        let ops = format!(
            r#"[{{"kind":"addWorkspace","name":"Work","id":"{WORKSPACE}"}},
               {{"kind":"addGroup","parent":"{WORKSPACE}","name":"Docs","id":"{GROUP}"}},
               {{"kind":"addTab","parent":"{WORKSPACE}","name":"Example","url":"https://example.com/","id":"{TAB}"}}]"#
        );
        phone.apply_batch(ops, PHONE.to_vec(), 1_000.0).unwrap();
        let held = phone.revision();
        assert!(phone.changes_since(held - 1).unwrap().structural);
        phone
            .apply_batch(
                format!(r#"[{{"kind":"rename","id":"{TAB}","name":"Renamed"}}]"#),
                PHONE.to_vec(),
                2_000.0,
            )
            .unwrap();
        let renamed = phone.changes_since(held).unwrap();
        assert_eq!(
            (renamed.changed, renamed.structural),
            (vec![TAB.to_string()], false)
        );
        let row = phone.outline_rows(vec![TAB.into()]);
        assert_eq!(row, [phone.outline().remove(2)]);
        let held = phone.revision();
        phone
            .apply_batch(
                format!(r#"[{{"kind":"moveNode","id":"{TAB}","newParent":"{GROUP}"}}]"#),
                PHONE.to_vec(),
                3_000.0,
            )
            .unwrap();
        assert!(phone.changes_since(held).unwrap().structural);
    }

    /// A refused batch and a pass that brings nothing leave the revision
    /// where it was; a failed pass makes the app read everything.
    #[test]
    fn only_a_change_to_the_nodes_moves_the_revision() {
        let phone = SvalDocument::new();
        let held = phone.revision();
        assert!(
            phone
                .apply_batch(
                    r#"[{"kind":"remove","id":"nope"}]"#.into(),
                    PHONE.to_vec(),
                    1.0
                )
                .is_err()
        );
        phone
            .sync(
                KEY.to_vec(),
                PHONE.to_vec(),
                "workspaces".into(),
                vec![],
                2.0,
                true,
                None,
                None,
            )
            .unwrap();
        assert_eq!(phone.revision(), held);
        assert!(
            phone
                .sync(
                    KEY.to_vec(),
                    vec![1; 3],
                    "workspaces".into(),
                    vec![],
                    3.0,
                    true,
                    None,
                    None
                )
                .is_err()
        );
        assert_eq!(phone.changes_since(held), None);
    }

    #[test]
    fn kagi_tokens_are_issued_through_the_bindings() {
        let issuer = crate::privacy_pass::tests::Issuer::new(
            privacypass::TokenType::BatchedTokenRistretto255,
        );
        let request = kagi_token_request(issuer.header.clone(), 2).unwrap();
        let tokens = kagi_token_finalize(request.state, issuer.answer(&request.body)).unwrap();
        assert_eq!(tokens.len(), 2);
    }

    #[test]
    fn a_bad_kagi_challenge_is_refused_with_its_code() {
        let Err(EngineError::Refused { code, .. }) = kagi_token_request("Basic".to_owned(), 1)
        else {
            panic!("a non-Privacy Pass challenge was accepted");
        };
        assert_eq!(code, "invalid_challenge");
    }

    fn desktop_publish() -> PeerFile {
        let desktop = SvalDocument::new();
        let ops = format!(
            r#"[{{"kind":"addWorkspace","name":"Work","id":"{WORKSPACE}"}},
               {{"kind":"addGroup","parent":"{WORKSPACE}","name":"Docs","id":"{GROUP}"}},
               {{"kind":"addTab","parent":"{GROUP}","name":"Example","url":"https://example.com/","id":"{TAB}"}},
               {{"kind":"setAppearance","id":"{WORKSPACE}","color":"blue","emoji":"💼"}},
               {{"kind":"setSource","id":"{GROUP}","service":"rss","host":"example.com","query":"https://example.com/feed.xml","everyMinutes":30}},
               {{"kind":"setLabel","id":"{TAB}","label":"Mine"}}]"#
        );
        desktop.apply_batch(ops, DESKTOP.to_vec(), 1_000.0).unwrap();
        let result = desktop
            .sync(
                KEY.to_vec(),
                DESKTOP.to_vec(),
                "workspaces".into(),
                vec![],
                2_000.0,
                true,
                None,
                None,
            )
            .unwrap();
        PeerFile {
            path: result.write_path.unwrap(),
            bytes: result.write_bytes.unwrap(),
        }
    }

    #[test]
    fn an_agent_workspace_row_names_the_device_that_paired_the_agent() {
        let desktop = SvalDocument::new();
        let ops = r#"[{"kind":"addAgentWorkspace","name":"Fix the build","agentLabel":"Claude Code","id":"00000000-0000-0000-0000-000000000030"}]"#;
        desktop
            .apply_batch(ops.into(), DESKTOP.to_vec(), 1_000.0)
            .unwrap();
        let row = &desktop.outline()[0];
        assert_eq!(row.agent.as_deref(), Some("Claude Code"));
        assert_eq!(row.agent_device.as_deref(), Some(&DESKTOP[..]));
    }

    #[test]
    fn a_tab_row_carries_its_trail_while_it_names_the_tabs_address() {
        let desktop = SvalDocument::new();
        let ops = r#"[{"kind":"addWorkspace","name":"W","id":"00000000-0000-0000-0000-000000000050"},
                      {"kind":"addTab","parent":"00000000-0000-0000-0000-000000000050","name":"Sign in",
                       "url":"https://accounts.example/","id":"00000000-0000-0000-0000-000000000051"},
                      {"kind":"setContent","id":"00000000-0000-0000-0000-000000000051","name":"Sign in",
                       "url":"https://accounts.example/",
                       "back":[{"url":"https://meet.example/abc","name":"Call"}],
                       "forward":[{"url":"https://accounts.example/done","name":"Done"}]}]"#;
        desktop
            .apply_batch(ops.into(), DESKTOP.to_vec(), 1_000.0)
            .unwrap();
        let row = &desktop.outline()[1];
        let step = |url: &str, name: &str| TrailStep {
            url: url.into(),
            name: name.into(),
        };
        assert_eq!(row.back, vec![step("https://meet.example/abc", "Call")]);
        assert_eq!(
            row.forward,
            vec![step("https://accounts.example/done", "Done")]
        );

        // A build that predates the trail carries it to another address.
        let mut doc = desktop.doc().clone();
        let tab = crate::ops::parse_id("00000000-0000-0000-0000-000000000051").unwrap();
        doc.node_mut(tab).unwrap().content.url = Some("https://elsewhere.example/".into());
        let row = &SvalDocument::holding(doc).outline()[1];
        assert!(row.back.is_empty() && row.forward.is_empty());
    }

    /// A node of a kind a newer build wrote reaches the app under the name
    /// it arrived with.
    #[test]
    fn a_row_of_a_kind_a_newer_build_wrote_keeps_its_name() {
        let mut doc = crate::types::test_support::base_doc();
        let ws = crate::types::test_support::ws_of(&doc);
        let mut node = doc.nodes[&ws].clone();
        node.kind = NodeKind::Unknown("board".into());
        node.placement.parent = Some(ws);
        doc.nodes.insert(crate::types::test_support::uid(70), node);
        let rows = SvalDocument::holding(doc).outline();
        assert_eq!(rows[1].kind, NodeKind::Unknown("board".into()));
    }

    #[test]
    fn a_workspace_row_carries_a_preset_as_its_token_and_a_custom_colour_as_json() {
        let desktop = SvalDocument::new();
        let ops = r#"[{"kind":"addWorkspace","name":"Work","id":"00000000-0000-0000-0000-000000000040"},
                      {"kind":"addWorkspace","name":"Home","id":"00000000-0000-0000-0000-000000000041"},
                      {"kind":"setAppearance","id":"00000000-0000-0000-0000-000000000040","color":"blue"},
                      {"kind":"setAppearance","id":"00000000-0000-0000-0000-000000000041","color":{"h":200,"c":0.12,"l":0.3,"mode":"dark"}}]"#;
        desktop
            .apply_batch(ops.into(), DESKTOP.to_vec(), 1_000.0)
            .unwrap();
        let rows = desktop.outline();
        let color = |name: &str| {
            rows.iter()
                .find(|row| row.name == name)
                .unwrap()
                .color
                .clone()
                .unwrap()
        };
        assert_eq!(color("Work"), "blue");
        let custom: serde_json::Value = serde_json::from_str(&color("Home")).unwrap();
        assert_eq!(
            custom,
            serde_json::json!({ "h": 200.0, "c": 0.12, "l": 0.3, "mode": "dark" })
        );
    }

    #[test]
    fn a_phone_reads_a_desktops_settings() {
        let desktop = SvalDocument::new();
        let ops = r#"[{"kind":"setSetting","key":"browser.sval.javascript.site.example.com","valueJson":"\"block\""},
                      {"kind":"setSetting","key":"javascript.enabled","valueJson":"true"}]"#;
        desktop
            .apply_batch(ops.into(), DESKTOP.to_vec(), 1_000.0)
            .unwrap();
        let published = desktop
            .sync(
                KEY.to_vec(),
                DESKTOP.to_vec(),
                "settings".into(),
                vec![],
                2_000.0,
                true,
                None,
                None,
            )
            .unwrap();
        let phone = SvalDocument::new();
        phone
            .sync(
                KEY.to_vec(),
                PHONE.to_vec(),
                "settings".into(),
                vec![PeerFile {
                    path: published.write_path.unwrap(),
                    bytes: published.write_bytes.unwrap(),
                }],
                3_000.0,
                true,
                None,
                None,
            )
            .unwrap();
        let settings: serde_json::Value =
            serde_json::from_str(&phone.settings_json().unwrap()).unwrap();
        assert_eq!(
            settings["browser.sval.javascript.site.example.com"],
            "block"
        );
        assert_eq!(settings["javascript.enabled"], true);
    }

    #[test]
    fn a_phone_reads_what_a_desktop_published_as_an_ordered_outline() {
        let file = desktop_publish();
        let phone = SvalDocument::new();
        let result = phone
            .sync(
                KEY.to_vec(),
                PHONE.to_vec(),
                "workspaces".into(),
                vec![file],
                3_000.0,
                true,
                None,
                None,
            )
            .unwrap();
        // A phone with no data in the old format keeps a `.loro` file.
        assert_eq!(
            result.write_path.unwrap(),
            loro_path(KEY.to_vec(), "workspaces".into(), PHONE.to_vec()).unwrap()
        );
        let rows: Vec<_> = phone
            .outline()
            .into_iter()
            .map(|row| (row.depth, row.kind, row.name, row.url, row.parent_id))
            .collect();
        let workspace = &phone.outline()[0];
        assert_eq!(workspace.color.as_deref(), Some("blue"));
        assert_eq!(workspace.emoji.as_deref(), Some("💼"));
        assert!(workspace.agent.is_none() && !workspace.isolated);
        assert_eq!(workspace.source, None);
        let group = phone
            .outline()
            .into_iter()
            .find(|row| row.id == GROUP)
            .unwrap();
        assert_eq!(
            group.source,
            Some(FeedSource {
                service: "rss".into(),
                host: "example.com".into(),
                query: "https://example.com/feed.xml".into(),
                every_minutes: 30,
                hide_read: false,
            })
        );
        let tab = phone
            .outline()
            .into_iter()
            .find(|row| row.id == TAB)
            .unwrap();
        assert_eq!(tab.label.as_deref(), Some("Mine"));
        assert_eq!(tab.name, "Example");
        assert_eq!(
            rows,
            vec![
                (0, NodeKind::Workspace, "Work".into(), None, None),
                (
                    1,
                    NodeKind::Group,
                    "Docs".into(),
                    None,
                    Some(WORKSPACE.into())
                ),
                (
                    2,
                    NodeKind::Tab,
                    "Example".into(),
                    Some("https://example.com/".into()),
                    Some(GROUP.into())
                ),
            ]
        );
    }

    #[test]
    fn the_published_file_sits_where_the_prefix_names_it() {
        let file = desktop_publish();
        let prefix = sync_prefix(KEY.to_vec(), "workspaces".into()).unwrap();
        assert!(file.path.starts_with(&format!("{prefix}/")));
        assert!(is_device_file(KEY.to_vec(), "workspaces".into(), file.path).unwrap());
    }

    #[test]
    fn the_folder_layout_the_app_reads_is_the_engines() {
        assert_eq!(top_dir_name(), crate::store::TOP_DIR);
        assert!(is_top_dir_name("sval".into()));
        assert!(!is_top_dir_name("Sval".into()));
        assert_eq!(shared_root_of("/Sval/sval".into()), "/Sval");
        assert_eq!(shared_root_of("/Sval".into()), "/Sval");
    }

    #[test]
    fn an_offer_this_device_seals_opens_with_its_code_typed_bare() {
        let shown = generate_pairing_code().unwrap();
        assert_eq!(shown.len(), 14, "three groups of four, with two dashes");
        let offer = seal_pairing(KEY.to_vec(), shown.clone(), 1_000.0, 60_000.0).unwrap();
        let typed = shown.replace('-', "").to_lowercase();
        assert_eq!(open_pairing(offer.clone(), typed).unwrap(), KEY.to_vec());
        assert_eq!(pairing_expires_at(offer).unwrap(), 61_000.0);
    }

    #[test]
    fn a_pairing_offer_opens_with_the_typed_code_and_refuses_another() {
        // Sealed as a desktop seals it: under the grouped code it shows.
        let code = crate::pairing::generate_code().unwrap();
        let shown = crate::host::group_code_for_display(&code).unwrap();
        let offer = crate::host::seal_pairing_core(&KEY, &shown, 1_000.0, 60_000.0).unwrap();
        let typed = format!("{}{} {}", &code[..4], &code[4..8], code[8..].to_lowercase());
        assert_eq!(open_pairing(offer.clone(), typed).unwrap(), KEY.to_vec());
        assert_eq!(pairing_expires_at(offer.clone()).unwrap(), 61_000.0);
        let other = crate::pairing::generate_code().unwrap();
        assert!(matches!(
            open_pairing(offer, other),
            Err(EngineError::Refused { code, .. }) if code == "bad_pairing_code"
        ));
    }

    #[test]
    fn a_refusal_carries_the_hosts_code_and_reason() {
        let phone = SvalDocument::new();
        let err = phone
            .sync(
                KEY.to_vec(),
                vec![1; 3],
                "workspaces".into(),
                vec![],
                1.0,
                true,
                None,
                None,
            )
            .unwrap_err();
        assert!(matches!(
            err,
            EngineError::Refused { code, reason: Some(reason), .. }
                if code == "invalid_argument" && reason == "bad_device_id"
        ));
    }

    #[test]
    fn a_desktop_receives_the_edits_a_phone_makes() {
        let first = desktop_publish();
        let phone = SvalDocument::new();
        phone
            .sync(
                KEY.to_vec(),
                PHONE.to_vec(),
                "workspaces".into(),
                vec![first.clone()],
                3_000.0,
                true,
                None,
                None,
            )
            .unwrap();
        const ADDED: &str = "44444444-4444-4444-8444-444444444444";
        // The operations as the iPhone app spells them.
        for op in [
            format!(r#"[{{"kind":"rename","id":"{WORKSPACE}","name":"Home"}}]"#),
            format!(r#"[{{"kind":"remove","id":"{TAB}"}}]"#),
            format!(
                r#"[{{"kind":"addTab","parent":"{GROUP}","name":"https://sval.app/","url":"https://sval.app/","id":"{ADDED}"}}]"#
            ),
        ] {
            phone.apply_batch(op, PHONE.to_vec(), 4_000.0).unwrap();
        }
        let published = phone
            .sync(
                KEY.to_vec(),
                PHONE.to_vec(),
                "workspaces".into(),
                vec![first.clone()],
                5_000.0,
                true,
                None,
                None,
            )
            .unwrap();
        let phone_file = PeerFile {
            path: published.write_path.unwrap(),
            bytes: published.write_bytes.unwrap(),
        };
        let desktop = SvalDocument::new();
        desktop
            .sync(
                KEY.to_vec(),
                DESKTOP.to_vec(),
                "workspaces".into(),
                vec![first, phone_file],
                6_000.0,
                true,
                None,
                None,
            )
            .unwrap();
        let rows: Vec<_> = desktop
            .outline()
            .into_iter()
            .map(|row| (row.id, row.name))
            .collect();
        assert_eq!(
            rows,
            vec![
                (WORKSPACE.into(), "Home".into()),
                (GROUP.into(), "Docs".into()),
                (ADDED.into(), "https://sval.app/".into()),
            ]
        );
    }

    /// A device whose own copy starts empty under a new device id gets back
    /// what it made from the folder.
    #[test]
    fn a_phone_that_starts_again_under_a_new_id_keeps_what_it_made() {
        use std::collections::BTreeMap;
        const NEWS: &str = "44444444-4444-4444-8444-444444444444";
        let mut folder: BTreeMap<String, Vec<u8>> = BTreeMap::new();
        let pass = |doc: &SvalDocument,
                    device: &[u8],
                    folder: &mut BTreeMap<String, Vec<u8>>,
                    key: &[u8],
                    shared: bool,
                    now: f64| {
            let files = folder
                .iter()
                .map(|(path, bytes)| PeerFile {
                    path: path.clone(),
                    bytes: bytes.clone(),
                })
                .collect();
            let result = doc
                .sync(
                    key.to_vec(),
                    device.to_vec(),
                    "workspaces".into(),
                    files,
                    now,
                    shared,
                    None,
                    None,
                )
                .unwrap();
            if let (Some(path), Some(bytes)) = (result.write_path, result.write_bytes) {
                folder.insert(path, bytes);
            }
        };
        let names = |doc: &SvalDocument| -> Vec<String> {
            doc.outline()
                .into_iter()
                .filter(|row| row.depth == 0)
                .map(|row| row.name)
                .collect()
        };
        let desktop = SvalDocument::new();
        desktop
            .apply_batch(
                format!(r#"[{{"kind":"addWorkspace","name":"Work","id":"{WORKSPACE}"}}]"#),
                DESKTOP.to_vec(),
                1_000.0,
            )
            .unwrap();
        pass(&desktop, &DESKTOP, &mut folder, &KEY, true, 2_000.0);
        let phone = SvalDocument::new();
        pass(&phone, &PHONE, &mut folder, &KEY, true, 3_000.0);
        phone
            .apply_batch(
                format!(r#"[{{"kind":"addWorkspace","name":"News","id":"{NEWS}"}}]"#),
                PHONE.to_vec(),
                4_000.0,
            )
            .unwrap();
        pass(&phone, &PHONE, &mut folder, &KEY, true, 5_000.0);
        pass(&desktop, &DESKTOP, &mut folder, &KEY, true, 6_000.0);
        assert_eq!(names(&desktop), ["Work", "News"]);

        // The phone starts again: an empty copy, saved to its own storage
        // before it joins, as the app saves it, under a new id.
        let again: [u8; 16] = [3; 16];
        let fresh = SvalDocument::new();
        pass(
            &fresh,
            &again,
            &mut BTreeMap::new(),
            &[9; 32],
            false,
            6_500.0,
        );
        // Its document moves to Loro: a first pass over the folder backs up
        // the phone's own file there, if it has one, and the next meets the
        // folder.
        for now in [7_000.0, 7_100.0] {
            pass(&fresh, &again, &mut folder, &KEY, true, now);
        }
        assert_eq!(
            names(&fresh),
            ["Work", "News"],
            "the phone gets back what it made"
        );
        pass(&desktop, &DESKTOP, &mut folder, &KEY, true, 8_000.0);
        assert_eq!(names(&desktop), ["Work", "News"], "the desktop keeps it");
    }

    /// A phone that starts again under its old id gets back what it made
    /// too: the engine takes the id's earlier writes back.
    #[test]
    fn a_phone_that_starts_again_under_its_old_id_keeps_what_it_made() {
        use std::collections::BTreeMap;
        const NEWS: &str = "44444444-4444-4444-8444-444444444444";
        let mut folder: BTreeMap<String, Vec<u8>> = BTreeMap::new();
        let pass = |doc: &SvalDocument,
                    device: &[u8],
                    folder: &mut BTreeMap<String, Vec<u8>>,
                    key: &[u8],
                    shared: bool,
                    now: f64| {
            let files = folder
                .iter()
                .map(|(path, bytes)| PeerFile {
                    path: path.clone(),
                    bytes: bytes.clone(),
                })
                .collect();
            let result = doc
                .sync(
                    key.to_vec(),
                    device.to_vec(),
                    "workspaces".into(),
                    files,
                    now,
                    shared,
                    None,
                    None,
                )
                .unwrap();
            if let (Some(path), Some(bytes)) = (result.write_path, result.write_bytes) {
                folder.insert(path, bytes);
            }
        };
        let names = |doc: &SvalDocument| -> Vec<String> {
            doc.outline()
                .into_iter()
                .filter(|row| row.depth == 0)
                .map(|row| row.name)
                .collect()
        };
        let desktop = SvalDocument::new();
        desktop
            .apply_batch(
                format!(r#"[{{"kind":"addWorkspace","name":"Work","id":"{WORKSPACE}"}}]"#),
                DESKTOP.to_vec(),
                1_000.0,
            )
            .unwrap();
        pass(&desktop, &DESKTOP, &mut folder, &KEY, true, 2_000.0);
        let phone = SvalDocument::new();
        pass(&phone, &PHONE, &mut folder, &KEY, true, 3_000.0);
        phone
            .apply_batch(
                format!(r#"[{{"kind":"addWorkspace","name":"News","id":"{NEWS}"}}]"#),
                PHONE.to_vec(),
                4_000.0,
            )
            .unwrap();
        pass(&phone, &PHONE, &mut folder, &KEY, true, 5_000.0);
        pass(&desktop, &DESKTOP, &mut folder, &KEY, true, 6_000.0);
        assert_eq!(names(&desktop), ["Work", "News"]);

        // The phone starts again under the id it synced under: an empty
        // copy, saved to its own storage before it joins.
        let again = PHONE;
        let fresh = SvalDocument::new();
        pass(
            &fresh,
            &again,
            &mut BTreeMap::new(),
            &[9; 32],
            false,
            6_500.0,
        );
        // Its document moves to Loro: a first pass over the folder backs up
        // the phone's own file there, if it has one, and the next meets the
        // folder.
        for now in [7_000.0, 7_100.0] {
            pass(&fresh, &again, &mut folder, &KEY, true, now);
        }
        assert_eq!(
            names(&fresh),
            ["Work", "News"],
            "the phone gets back what it made"
        );
        pass(&desktop, &DESKTOP, &mut folder, &KEY, true, 8_000.0);
        assert_eq!(names(&desktop), ["Work", "News"], "the desktop keeps it");
    }

    /// A Workspace's pins come in the pins root's order, limited by scope, with a
    /// pinned folder followed by the favorites inside it, at any depth.
    #[test]
    fn pins_list_a_workspaces_row_in_order_with_folder_contents() {
        use crate::store::DeviceId;
        let by = DeviceId::from_bytes([1; 16]);
        let mut doc = Document::new();
        let add = |doc: &mut Document, kind, guid: &str, parent, name: &str, url: Option<&str>| {
            doc.add_favorite(
                kind,
                guid,
                parent,
                None,
                None,
                name,
                url.map(Into::into),
                by,
                1,
            )
        };
        let favorites = add(&mut doc, NodeKind::Folder, "toolbar_____", None, "", None);
        let root = add(&mut doc, NodeKind::Folder, "pins________", None, "", None);
        add(
            &mut doc,
            NodeKind::Favorite,
            "mail00000000",
            Some(root),
            "Mail",
            Some("https://mail.example/"),
        );
        let tools = add(
            &mut doc,
            NodeKind::Folder,
            "tools0000000",
            Some(root),
            "Tools",
            None,
        );
        let inner = add(
            &mut doc,
            NodeKind::Folder,
            "inner0000000",
            Some(tools),
            "Inner",
            None,
        );
        add(
            &mut doc,
            NodeKind::Favorite,
            "deep00000000",
            Some(inner),
            "Deep",
            Some("https://deep.example/"),
        );
        add(
            &mut doc,
            NodeKind::Favorite,
            "first0000000",
            Some(tools),
            "First",
            Some("https://first.example/"),
        );
        let work = add(
            &mut doc,
            NodeKind::Favorite,
            "work00000000",
            Some(root),
            "Work",
            Some("https://work.example/"),
        );
        add(
            &mut doc,
            NodeKind::Favorite,
            "script000000",
            Some(root),
            "Script",
            Some("javascript:alert(1)"),
        );
        add(
            &mut doc,
            NodeKind::Favorite,
            "plain0000000",
            Some(favorites),
            "Plain",
            Some("https://plain.example/"),
        );
        doc.set_pin_scope(
            work,
            Some(["work".to_string()].into_iter().collect()),
            by,
            6,
        );
        let pins = SvalDocument::holding(doc);
        let names = |workspace: &str| -> Vec<(String, Option<String>)> {
            pins.pins_all(vec!["work".into(), "home".into()])
                .remove(workspace)
                .unwrap()
                .into_iter()
                .map(|pin| (pin.name, pin.folder))
                .collect()
        };
        let tools_id = Some(tools.to_string());
        assert_eq!(
            names("home"),
            [
                ("Mail".into(), None),
                ("Tools".into(), None),
                ("Deep".into(), tools_id.clone()),
                ("First".into(), tools_id.clone()),
            ],
            "Inner sits before First, so Deep comes first; Work is limited to work, \
             the bookmarklet has no tile, and a favorite outside the pins root is no pin"
        );
        assert_eq!(names("work").len(), 5, "Work shows in work");
        let kinds: Vec<_> = pins
            .pins_all(vec!["home".into()])
            .remove("home")
            .unwrap()
            .into_iter()
            .map(|pin| (pin.name, pin.kind))
            .collect();
        assert_eq!(kinds[0], ("Mail".into(), "favorite".into()));
        assert_eq!(kinds[1], ("Tools".into(), "folder".into()));
    }

    /// A pinned folder's favorites are listed down to the depth the walk
    /// stops at, and no deeper.
    #[test]
    fn pins_stop_at_the_folder_depth_limit() {
        use crate::store::DeviceId;
        let by = DeviceId::from_bytes([1; 16]);
        let mut doc = Document::new();
        let root = doc.add_favorite(
            NodeKind::Folder,
            crate::types::PINS_GUID,
            None,
            None,
            None,
            "",
            None,
            by,
            1,
        );
        let mut folder = doc.add_favorite(
            NodeKind::Folder,
            "top000000000",
            Some(root),
            None,
            None,
            "Top",
            None,
            by,
            1,
        );
        for depth in 1..=32 {
            folder = doc.add_favorite(
                NodeKind::Folder,
                &format!("fold{depth:08}"),
                Some(folder),
                None,
                None,
                format!("Folder {depth}"),
                None,
                by,
                1,
            );
            doc.add_favorite(
                NodeKind::Favorite,
                &format!("page{depth:08}"),
                Some(folder),
                None,
                None,
                format!("Page {depth}"),
                Some(format!("https://{depth}.example/")),
                by,
                1,
            );
        }
        let pins = SvalDocument::holding(doc);
        let names: Vec<_> = pins
            .pins_all(vec!["home".into()])
            .remove("home")
            .unwrap()
            .into_iter()
            .map(|pin| pin.name)
            .collect();
        assert!(names.contains(&"Page 31".to_string()), "{names:?}");
        assert!(!names.contains(&"Page 32".to_string()), "{names:?}");
    }

    /// A phone names a visit it added by `visit_id` to give it the title its
    /// page loads later.
    #[test]
    fn a_visit_named_by_its_id_takes_a_title() {
        let phone = SvalDocument::new();
        let add =
            r#"[{"kind":"addVisit","url":"https://a.example/","transition":1,"visitedAt":10.0}]"#;
        phone.apply_batch(add.into(), PHONE.to_vec(), 20.0).unwrap();
        let id = visit_id(PHONE.to_vec(), "https://a.example/".into(), 10.0).unwrap();
        let title = format!(r#"[{{"kind":"setVisitTitle","id":"{id}","title":"A page"}}]"#);
        phone.apply_batch(title, PHONE.to_vec(), 30.0).unwrap();
        let visits: serde_json::Value =
            serde_json::from_str(&phone.visits_json().unwrap()).unwrap();
        assert_eq!(visits[0]["id"], id);
        assert_eq!(visits[0]["title"], "A page");
        assert_eq!(visits[0]["url"], "https://a.example/");
    }

    /// A phone reads the notes a page holds, and removes the page node with
    /// its last note by the page's id.
    #[test]
    fn a_phone_reads_a_page_s_notes_and_removes_the_page() {
        let phone = SvalDocument::new();
        let page = "https://a.example/";
        let note = "6f1c2a52-6a4e-4f3b-9d7e-2b0f6f3c1a01";
        let reply = "6f1c2a52-6a4e-4f3b-9d7e-2b0f6f3c1a02";
        let ops = format!(
            r#"[{{"kind":"addMarkupNote","id":"{note}","page":"{page}",
                 "annotationJson":"{{\"bodyValue\":\"Source?\"}}"}},
               {{"kind":"addMarkupNote","id":"{reply}","page":"{page}","parent":"{note}",
                 "annotationJson":"{{\"bodyValue\":\"Here\"}}"}}]"#
        );
        phone.apply_batch(ops, PHONE.to_vec(), 20.0).unwrap();
        let notes: serde_json::Value =
            serde_json::from_str(&phone.markup_json(page.into()).unwrap()).unwrap();
        assert_eq!(notes[0]["id"], note);
        assert_eq!(notes[0]["replyTo"], serde_json::Value::Null);
        assert_eq!(notes[0]["annotation"]["bodyValue"], "Source?");
        assert_eq!(notes[1]["replyTo"], note);
        let pages: serde_json::Value =
            serde_json::from_str(&phone.markup_pages_json().unwrap()).unwrap();
        assert_eq!(pages[0]["page"], page);
        assert_eq!(pages[0]["notes"], 1);

        let id = markup_page_id(page.into()).unwrap();
        let ops = format!(r#"[{{"kind":"remove","id":"{note}"}},{{"kind":"remove","id":"{id}"}}]"#);
        phone.apply_batch(ops, PHONE.to_vec(), 30.0).unwrap();
        assert_eq!(phone.markup_json(page.into()).unwrap(), "[]");
        assert_eq!(phone.markup_pages_json().unwrap(), "[]");
    }

    #[test]
    fn a_phone_lists_the_history_weeks_newest_first() {
        let phone = SvalDocument::new();
        let ops = r#"[{"kind":"touchShard","name":"history-2026-W41"},
                      {"kind":"touchShard","name":"history-2026-W42"}]"#;
        phone.apply_batch(ops.into(), PHONE.to_vec(), 20.0).unwrap();
        let shards: serde_json::Value =
            serde_json::from_str(&phone.shards_json().unwrap()).unwrap();
        assert_eq!(shards[0]["name"], "history-2026-W42");
        assert_eq!(shards[1]["name"], "history-2026-W41");
        assert_eq!(shards[1]["changedAt"], 20);
    }

    /// A phone adding a favorite to a folder it adds in the same batch names
    /// the folder by `favorite_id`.
    #[test]
    fn a_favorite_added_under_a_folder_named_by_its_guid_lands_in_it() {
        let phone = SvalDocument::new();
        let toolbar = favorite_id("toolbar_____".into());
        let ops = format!(
            r#"[{{"kind":"addFavorite","favoriteKind":"folder","guid":"toolbar_____","name":""}},
               {{"kind":"addFavorite","favoriteKind":"favorite","guid":"mail00000000",
                 "parent":"{toolbar}","name":"Mail","url":"https://mail.example/"}}]"#
        );
        phone.apply_batch(ops, PHONE.to_vec(), 20.0).unwrap();
        let rows: serde_json::Value =
            serde_json::from_str(&phone.favorites_json().unwrap()).unwrap();
        assert_eq!(rows[0]["id"], toolbar);
        assert_eq!(rows[1]["name"], "Mail");
        assert_eq!(rows[1]["parent"], toolbar);
    }

    /// A phone removing a site's setting names its node by `setting_id`,
    /// and the document keeps no key naming the site.
    #[test]
    fn a_setting_removed_by_its_id_leaves_no_key() {
        let phone = SvalDocument::new();
        let site = "browser.sval.javascript.site.example.com";
        let ops = format!(
            r#"[{{"kind":"setSetting","key":"{site}","valueJson":"\"block\""}},
               {{"kind":"setSetting","key":"javascript.enabled","valueJson":"true"}}]"#
        );
        phone.apply_batch(ops, PHONE.to_vec(), 20.0).unwrap();
        let ops = format!(
            r#"[{{"kind":"remove","id":"{}"}}]"#,
            setting_id(site.into())
        );
        phone.apply_batch(ops, PHONE.to_vec(), 30.0).unwrap();
        assert_eq!(
            phone.settings_json().unwrap(),
            r#"{"javascript.enabled":true}"#
        );
    }

    /// The folder holds what cloud clients write beside a device's file, and
    /// none of it is a device's state.
    #[test]
    fn only_a_devices_file_or_its_copy_is_a_device_file() {
        let file = desktop_publish();
        let prefix = sync_prefix(KEY.to_vec(), "workspaces".into()).unwrap();
        let copy = file.path.replace(".json", " (1).json");
        assert!(is_device_file(KEY.to_vec(), "workspaces".into(), copy).unwrap());
        for kept in [".loro", ".premigration"] {
            let path = file.path.replace(".json", kept);
            assert!(is_device_file(KEY.to_vec(), "workspaces".into(), path).unwrap());
        }
        for path in [
            format!("{prefix}/.DS_Store"),
            format!("{prefix} (1)/{}", file.path.rsplit('/').next().unwrap()),
        ] {
            assert!(
                !is_device_file(KEY.to_vec(), "workspaces".into(), path.clone()).unwrap(),
                "{path}"
            );
        }
    }
}
