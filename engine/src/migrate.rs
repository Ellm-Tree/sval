// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! Moving one device's document from its `.json` file to Loro (Loro sync
//! spec, "Moving one device to Loro" and "Keeping the old data safe").
//!
//! A profile pass moves the document in two passes, one write each: the
//! first copies the own `.json` byte for byte to `<device>.premigration`,
//! the second reads that copy back, seeds a Loro document from the
//! document as it stands, checks it, and writes the profile's `<device>.loro`,
//! the commit point. Until then the document syncs in the old format, and
//! the `.json` file is never written by this build again once it moves.
//!
//! The seed is this device's own view, and it is never published as it
//! stands: the first shared pass after the commit ([`reconcile`]) builds the
//! document again from every other Loro device's file and carries onto it,
//! as new operations, only what this device's view decides. Loro would
//! otherwise settle the seed against those files by its own counters, and a
//! seeded value could override another device's later edit, or a seeded tab
//! come back over another device's close.

use std::collections::{BTreeMap, BTreeSet};

use loro::{ExportMode, Frontiers, LoroDoc, LoroError, VersionVector};

use crate::crypto::{self, Key};
use crate::loro_doc::{self, LEGACY, STAMPED};
use crate::loro_file::{self, LoroFile, OldView};
use crate::store::{self, DeviceId, StorageProvider};
use crate::sync::{FileCopies, SyncReport, Target};
use crate::types::{Document, Error, NodeId, Timestamp};

/// What one profile pass of a moving document writes.
pub(crate) enum Step {
    /// The own `.json` file's bytes, to be written at its `.premigration`
    /// path.
    Backup { path: String, bytes: Vec<u8> },
    /// The profile's `.loro` file, sealed for `path`, with the Loro document
    /// it holds.
    Commit {
        path: String,
        sealed: Vec<u8>,
        file: Box<LoroFile>,
        loro: LoroDoc,
    },
}

/// Whether the document in `store`, this device's profile, has yet to move:
/// it has no `.loro` file. Once it has one it never moves again, and the
/// host puts a `.loro` file that went missing back from its copies before a
/// pass reads the profile.
pub(crate) fn pending<S: StorageProvider>(
    store: &S,
    key: &Key,
    workspace: &str,
    device: DeviceId,
) -> bool {
    matches!(
        store.read(&store::loro_path(key, workspace, device)),
        Err(Error::NotFound(_))
    )
}

/// Whether the document in `store`, this device's profile, has no data in
/// either format: no `.loro` file, no `.json` file and no `.premigration`
/// copy. Such a document is born in Loro, with no old view to reconcile,
/// and spends no pass on a move. A file that is there and cannot be read
/// leaves the document to the passes that report it.
pub(crate) fn born_in_loro<S: StorageProvider>(
    store: &S,
    key: &Key,
    workspace: &str,
    device: DeviceId,
) -> bool {
    [
        store::loro_path(key, workspace, device),
        store::device_path(key, workspace, device),
        store::premigration_path(key, workspace, device),
    ]
    .iter()
    .all(|path| matches!(store.read(path), Err(Error::NotFound(_))))
}

/// The write that leaves a byte-for-byte copy of this device's own `.json`
/// file in `store` at its `.premigration` path, or `None` when the copy
/// already matches it or there is no such file. A copy that differs is
/// replaced: the file changed after it was taken, and a copy is checked
/// against the file before anything moves.
pub(crate) fn backup<S: StorageProvider>(
    store: &S,
    key: &Key,
    workspace: &str,
    device: DeviceId,
) -> Result<Option<(String, Vec<u8>)>, Error> {
    let Some(json) = own_json(store, key, workspace, device)? else {
        return Ok(None);
    };
    let path = store::premigration_path(key, workspace, device);
    match store.read(&path) {
        Ok(copy) if copy == json => Ok(None),
        Ok(_) | Err(Error::NotFound(_)) => Ok(Some((path, json))),
        Err(err) => Err(err),
    }
}

/// The write that leaves the stub ([`crypto::stub`]) at this device's own
/// `.json` path in `store`, the shared folder, once the document is on
/// Loro there: once `store` lists its `.loro` file. Until a copy of the
/// `.json` file matches it at its `.premigration` path, the write is that
/// copy ([`backup`]), so the stub never replaces bytes kept nowhere else.
/// With no `.json` file at all, as for a device born in Loro, the stub
/// goes there too. `None` when there is no `.loro` file yet, a stub, or a
/// `.json` file the folder does not list.
///
/// Every build that reads only the old format skips the stub as a file
/// from a newer build, and says this device runs a newer version.
pub(crate) fn stub_step<S: StorageProvider>(
    store: &S,
    key: &Key,
    workspace: &str,
    device: DeviceId,
) -> Result<Option<(String, Vec<u8>)>, Error> {
    let listed = store.list(&format!("{}/", store::workspace_dir(key, workspace)))?;
    if !listed.contains(&store::loro_path(key, workspace, device)) {
        return Ok(None);
    }
    if let Some(write) = backup(store, key, workspace, device)? {
        return Ok(Some(write));
    }
    let path = store::device_path(key, workspace, device);
    let absent = matches!(store.read(&path), Err(Error::NotFound(_)));
    // The bridge reads the `.json` file only as the folder lists it, so the
    // stub waits until a pass could read it.
    if !absent && (!listed.contains(&path) || own_json(store, key, workspace, device)?.is_none()) {
        return Ok(None);
    }
    let stub = crypto::stub(key, &path)?;
    Ok(Some((path, stub)))
}

/// This device's own `.json` file in `store`, or `None` when there is none.
/// A stub ([`crypto::stub`]) holds nothing, so it is none.
fn own_json<S: StorageProvider>(
    store: &S,
    key: &Key,
    workspace: &str,
    device: DeviceId,
) -> Result<Option<Vec<u8>>, Error> {
    let path = store::device_path(key, workspace, device);
    match store.read(&path) {
        Ok(bytes) => {
            let stub = matches!(
                crypto::open_format(key, path.as_bytes(), &bytes),
                Ok((crypto::Format::Loro, _))
            );
            Ok((!stub).then_some(bytes))
        }
        Err(Error::NotFound(_)) => Ok(None),
        Err(err) => Err(err),
    }
}

/// The one write of a profile pass over a document that has yet to move:
/// the backup while it is not in place, then the checked `.loro` file,
/// seeded from `doc` under `peer`.
///
/// The old view kept beside it holds `doc`'s watermarks and every node id it
/// holds, for [`reconcile`].
pub(crate) fn profile_step<S: StorageProvider>(
    store: &S,
    key: &Key,
    device: DeviceId,
    workspace: &str,
    doc: &Document,
    peer: u64,
) -> Result<Step, Error> {
    if let Some((path, bytes)) = backup(store, key, workspace, device)? {
        return Ok(Step::Backup { path, bytes });
    }
    let mut synced = doc.clone();
    synced.nodes.retain(|_, node| !node.content.local);
    let local = doc
        .nodes
        .iter()
        .filter(|(_, node)| node.content.local)
        .map(|(id, node)| (*id, node.clone()))
        .collect();
    let loro = LoroDoc::new();
    loro.set_peer_id(peer)?;
    loro_doc::seed(&loro, &synced)?;
    let snapshot = loro.export(ExportMode::Snapshot).map_err(LoroError::from)?;
    let file = LoroFile {
        snapshot,
        local,
        vv: loro.oplog_vv(),
        seen: BTreeMap::new(),
        old_view: Some(view_of(doc)),
    };
    let path = store::loro_path(key, workspace, device);
    let sealed = loro_file::seal(key, &path, &file)?;
    Ok(Step::Commit {
        path,
        sealed,
        file: Box::new(file),
        loro,
    })
}

/// A profile pass over a document that has yet to move ([`pending`]).
///
/// It reads the own `.json` file as the old format's pass does, and makes
/// that pass's one write the migration's: the backup, or the commit. An
/// error fails the pass, and a later pass tries again. A `.json` file that
/// cannot be read is never moved from, so the old format's pass keeps it as
/// it is.
#[expect(clippy::too_many_arguments)]
pub(crate) fn profile_pass<S: StorageProvider>(
    store: &S,
    key: &Key,
    device: DeviceId,
    workspace: &str,
    doc: &mut Document,
    now: Timestamp,
    clamp_from: Option<Timestamp>,
    copies: &mut FileCopies,
) -> Result<SyncReport, Error> {
    copies.migrating = true;
    let old = |doc: &mut Document, copies: &mut FileCopies, write: bool| {
        crate::sync::old_pass(
            store,
            key,
            device,
            workspace,
            doc,
            now,
            Target::Profile,
            clamp_from,
            copies,
            write,
        )
    };
    // The pass writes nothing, so nothing stamps the document as this
    // device's, and the old format would read the profile's own file as a
    // peer's: its absence rule would drop what this copy took in since the
    // file was written.
    doc.written_by.get_or_insert(device);
    let report = old(doc, copies, false)?;
    if report.refused_write {
        return Ok(report);
    }
    let peer = crate::sync_loro::session_peer(copies)?;
    match profile_step(store, key, device, workspace, doc, peer)? {
        Step::Backup { path, bytes } => store.write(&path, &bytes)?,
        Step::Commit {
            path,
            sealed,
            file,
            loro,
        } => {
            store.write(&path, &sealed)?;
            crate::sync_loro::adopt(copies, loro, doc, sealed, *file);
            copies.migrating = false;
        }
    }
    Ok(report)
}

/// Carries what this device's document `ours` holds since it moved onto
/// `onto`, a fresh document holding every other Loro device's file, as new
/// operations, then commits. `views` holds the old view of every device that
/// has moved, this one's `own_view` among them: what its `.json` file showed
/// when it moved. `own_view` is recorded beside the seed, so every device
/// that later meets the seed runs its absence rule ([`apply_views`]).
///
/// What the old format gave this device, and every close an old view
/// decides, is written under `onto`'s peer, the seed, and recorded in the
/// document as one ([`loro_doc::register_seed`]). What this device did in
/// Loro since it moved is written under `after`, which every later edit
/// uses. A seed's every value is then an old-format value with its
/// old-format stamp, which [`settle_seeds`] can weigh against another
/// seed's.
///
/// Node by node:
///
/// - **Closed on `onto`:** stays closed. Another device closed it, and this
///   device kept it only because it had not seen the close.
/// - **Closed in `ours`, open on `onto` or never held there:** this device
///   closed it after it moved, so it closes.
/// - **Closed by a device before it moved:** a node some old view lacks,
///   whose every old-format stamp, as each side holds it, that view's
///   watermarks cover, is one that device saw and closed before it moved. It
///   closes, whatever was edited in Loro since, as a close beats an edit. A
///   node born in Loro has no old-format stamps, so no absence closes it.
///   Only old-format stamps and watermarks are compared here.
/// - **Open on `onto`, held by `ours`:** each value that differs is set
///   when this device edited it in Loro, and otherwise stands when the other
///   device did. When neither did, the two old-format stamps decide.
/// - **Held by `ours` only:** it is added as `ours` holds it.
/// - **Open on `onto` only:** it stays.
///
/// Document-level fields `onto` lacks are added.
pub(crate) fn reconcile(
    ours: &LoroDoc,
    views: &[OldView],
    own_view: &OldView,
    onto: &LoroDoc,
    after: u64,
) -> Result<(), Error> {
    let seed = onto.peer_id();
    let mine = loro_doc::to_document(ours)?;
    let theirs = loro_doc::to_document(onto)?;
    let ids: BTreeSet<NodeId> = mine
        .nodes
        .keys()
        .chain(theirs.nodes.keys())
        .copied()
        .collect();
    let mut edits = Vec::new();
    let mut flags = Vec::new();
    let mut closed_here = Vec::new();
    for id in ids {
        let held_here = loro_doc::held_values(ours, id);
        if held_here.is_none() && loro_doc::is_closed(ours, id) {
            closed_here.push(id);
            continue;
        }
        let held_there = loro_doc::held_values(onto, id);
        let mut legacies = Vec::new();
        if held_here.is_some() {
            legacies.push(legacy_of(ours, id)?);
        }
        if held_there.is_some() {
            legacies.push(legacy_of(onto, id)?);
        }
        let closed_before = views.iter().any(|view| {
            !view.ids.contains(&id) && legacies.iter().all(|legacy| covered(legacy, &view.seen))
        });
        if closed_before {
            loro_doc::close_node(onto, id)?;
            continue;
        }
        let Some((values, native)) = held_here else {
            continue;
        };
        let ours_legacy = legacy_of(ours, id)?;
        let old_here = |key: &str, text: &str| loro_doc::holds_as_old(ours, id, key, text);
        // A node `onto` holds as closed takes no write.
        let (old, edited) = match held_there {
            None => split_added(values, &ours_legacy, old_here),
            Some((held, _)) => {
                let theirs_legacy = legacy_of(onto, id)?;
                let old_there = |key: &str, text: &str| loro_doc::holds_as_old(onto, id, key, text);
                carried(
                    (&values, native, &ours_legacy, old_here),
                    (&held, &theirs_legacy, old_there),
                )?
            }
        };
        if !old.is_empty() {
            loro_doc::write_values(onto, id, &old, native)?;
        }
        if !edited.is_empty() {
            edits.push((id, edited, native));
        }
        // The carry rules weigh the string values. Every other value, the
        // marks of old-format stamps among them, is carried as this device
        // holds it.
        let mut raw = loro_doc::raw_values(ours, id).unwrap_or_default();
        raw.retain(|_, value| !matches!(value, loro::LoroValue::String(_)));
        flags.push((id, raw));
    }
    let held = loro_doc::held_fields(onto);
    let missing: BTreeMap<String, String> = loro_doc::held_fields(ours)
        .into_iter()
        .filter(|(key, _)| !held.contains_key(key))
        .collect();
    loro_doc::write_fields(onto, &missing)?;
    loro_doc::record_view(onto, seed, own_view)?;
    onto.commit();

    // What this device did in Loro before it met the folder is an edit made
    // in Loro, written under the peer that follows the seed's.
    let end = onto.oplog_vv().get(&seed).copied().unwrap_or(0);
    onto.set_peer_id(after)?;
    for (id, edited, native) in edits {
        loro_doc::write_values(onto, id, &edited, native)?;
    }
    for (id, raw) in flags {
        loro_doc::write_raw(onto, id, &raw)?;
    }
    for id in closed_here {
        loro_doc::close_node(onto, id)?;
    }
    // A node this device closed, which no Loro file holds, is still in the
    // `.json` files of devices on older builds when it held it at its move,
    // and in this device's profile until a pass keeps what this one did.
    // `onto` records the close, so neither the bridge nor a reconcile run
    // again from that profile adds it back.
    let closed: BTreeSet<NodeId> = own_view
        .ids
        .iter()
        .copied()
        .filter(|id| loro_doc::is_closed(ours, *id))
        .chain(loro_doc::closed_nodes(ours))
        .collect();
    for id in closed {
        if !loro_doc::is_closed(onto, id) && loro_doc::held_values(onto, id).is_none() {
            loro_doc::copy_close(onto, ours, id)?;
        }
    }
    loro_doc::register_seed(onto, seed, end)?;
    onto.commit();
    Ok(())
}

/// The values of a node only this device holds, as `ours` holds them, split
/// into those the old format gave it and those edited in Loro, as `old_here`
/// tells them apart. A node born in Loro has no `legacy` stamps, and all of
/// it is an edit.
fn split_added(
    values: BTreeMap<String, String>,
    legacy: &BTreeMap<String, Stamp>,
    old_here: impl Fn(&str, &str) -> bool,
) -> (Writes, Writes) {
    let mut old = BTreeMap::new();
    let mut edited = BTreeMap::new();
    for (key, value) in values {
        let edited_here =
            legacy.is_empty() || (STAMPED.contains(&key.as_str()) && !old_here(&key, &value));
        let side = if edited_here { &mut edited } else { &mut old };
        side.insert(key, Some(value));
    }
    (old, edited)
}

type Writes = BTreeMap<String, Option<String>>;

/// Runs the absence rule of each old view in `views` over every node `doc`
/// holds open, and commits: a node a view lacks, whose every `legacy`
/// stamp that view's watermarks cover, is one its device saw and closed
/// before it moved, and closes. A node with no `legacy` stamps, born in
/// Loro, is never closed by absence. Only old-format stamps and watermarks
/// are compared.
pub(crate) fn apply_views<'a>(
    doc: &LoroDoc,
    views: impl IntoIterator<Item = &'a OldView> + Clone,
) -> Result<(), Error> {
    for (id, legacy) in loro_doc::legacies(doc) {
        if closes(views.clone(), id, &legacy) {
            loro_doc::close_node(doc, id)?;
        }
    }
    doc.commit();
    Ok(())
}

/// Whether the absence rule of some old view in `views` closes the node
/// `id` holding the old-format stamps `legacy`: the view lacks it, and its
/// watermarks cover every one of those stamps ([`covered`]).
pub(crate) fn closes<'a>(
    views: impl IntoIterator<Item = &'a OldView>,
    id: NodeId,
    legacy: &BTreeMap<String, Stamp>,
) -> bool {
    views
        .into_iter()
        .any(|view| !view.ids.contains(&id) && covered(legacy, &view.seen))
}

/// Settles, after `doc` imported a peer's file, what a migration's seed won
/// over a version that never saw it ([`loro_doc::undo_seed_wins`]). The two
/// versions are `doc` as it stood before the import, `before` at
/// `before_vv`, and the file, at `file_vv`. A seed is told apart from other
/// operations by its peer, which `doc` records with how many operations
/// it made, so a version that never saw all of them is found by version
/// vectors alone. Commits, and says how many versions it read back.
pub(crate) fn settle_seeds(
    doc: &LoroDoc,
    before: &Frontiers,
    before_vv: &VersionVector,
    file_vv: &VersionVector,
) -> Result<usize, Error> {
    let seeds = loro_doc::seeds(doc);
    let held = doc.oplog_vv();
    let unseen = |vv: &VersionVector| -> Vec<u64> {
        seeds
            .iter()
            // A version that holds every operation of a seed holds what
            // the seed won, unless a later operation it also holds won
            // after, so only one that lacks some of them is read.
            .filter(|(peer, end)| vv.get(peer).copied().unwrap_or(0) < **end)
            // A seed whose operations this document doesn't hold, as after
            // a rebase replayed them, won nothing here.
            .filter(|(peer, _)| held.get(peer).is_some())
            .map(|(peer, _)| *peer)
            .collect()
    };
    let sides = [
        (before.clone(), unseen(before_vv)),
        (doc.vv_to_frontiers(file_vv), unseen(file_vv)),
    ];
    // Once a seed is in play, both versions are read: the one that saw it
    // may hold the newer value a settling on another device wrote, which
    // a settling here raced.
    if sides.iter().all(|(_, missing)| missing.is_empty()) {
        return Ok(0);
    }
    let mut read = 0;
    for (frontiers, missing) in sides {
        let side = doc.fork();
        // A version this document no longer holds, below its trim, cannot
        // be read back; its device rebases before its file imports.
        if side.checkout(&frontiers).is_err() {
            continue;
        }
        loro_doc::undo_seed_wins(doc, &side, &missing)?;
        read += 1;
    }
    doc.commit();
    Ok(read)
}

/// The `legacy` stamps Loro holds for the open node `id`.
fn legacy_of(doc: &LoroDoc, id: NodeId) -> Result<BTreeMap<String, Stamp>, Error> {
    Ok(loro_doc::node_meta(doc, id)?
        .map(|meta| meta.legacy)
        .unwrap_or_default())
}

pub(crate) type Stamp = (Option<DeviceId>, Timestamp);

/// The values of one node, held by both, that this device carries onto the
/// other's, those the old format gave it apart from those edited in Loro:
/// `Some` to set, `None` to remove. Each side is the node's Loro map by key,
/// the `legacy` stamps it holds, and whether a value is one an old-format
/// file gave it ([`loro_doc::holds_as_old`]); this device's side also says
/// whether the node is `native`.
fn carried(
    (ours, native, ours_legacy, old_here): (
        &BTreeMap<String, String>,
        bool,
        &BTreeMap<String, Stamp>,
        impl Fn(&str, &str) -> bool,
    ),
    (theirs, theirs_legacy, old_there): (
        &BTreeMap<String, String>,
        &BTreeMap<String, Stamp>,
        impl Fn(&str, &str) -> bool,
    ),
) -> Result<(Writes, Writes), Error> {
    let mut writes = BTreeMap::new();
    let mut edited = BTreeMap::new();
    let mut legacy = theirs_legacy.clone();
    for key in STAMPED {
        let (mine, other) = (ours.get(key), theirs.get(key));
        if mine == other {
            continue;
        }
        // An edit made in Loro is newer than every old-format value it
        // replaced on that device. Between two old-format values, their
        // own old-format stamps decide.
        let edited_here = mine.is_some_and(|text| !old_here(key, text));
        let edited_there = other.is_some_and(|text| !old_there(key, text));
        let at = |text: Option<&String>| {
            text.and_then(|text| loro_doc::stamp_in(key, text))
                .map(|(_, at)| at)
        };
        let take = edited_here || (!edited_there && (at(mine), mine) > (at(other), other));
        // The value takes this device's `legacy` stamp with it. A value
        // edited here is no old-format one, so it still reads as edited in
        // Loro.
        if take {
            let side = if edited_here {
                &mut edited
            } else {
                &mut writes
            };
            side.insert(key.to_string(), mine.cloned());
            match ours_legacy.get(key) {
                Some(stamp) => legacy.insert(key.to_string(), *stamp),
                None => legacy.remove(key),
            };
        }
    }
    if legacy != *theirs_legacy {
        writes.insert(
            LEGACY.to_string(),
            Some(serde_json::to_value(&legacy)?.to_string()),
        );
    }
    // The node's other values carry no stamp. One this device edited in
    // Loro is set, and one the other device lacks is added.
    for (key, value) in ours {
        if STAMPED.contains(&key.as_str()) || key == LEGACY {
            continue;
        }
        if !theirs.contains_key(key) {
            writes.insert(key.clone(), Some(value.clone()));
        } else if native && theirs.get(key) != Some(value) {
            edited.insert(key.clone(), Some(value.clone()));
        }
    }
    Ok((writes, edited))
}

/// The old view of `doc`, a document in the old format: its watermarks and
/// every node id it holds.
pub(crate) fn view_of(doc: &Document) -> OldView {
    OldView {
        seen: doc.seen.clone(),
        ids: doc.nodes.keys().copied().collect(),
    }
}

/// Whether the watermarks `seen` cover every old-format stamp in `legacy`,
/// so the device that kept them had seen every write the stamps record. A
/// stamp with no writer is covered by nothing, and neither are no stamps,
/// as the old format's absence rule reads them.
pub(crate) fn covered(
    legacy: &BTreeMap<String, Stamp>,
    seen: &BTreeMap<DeviceId, Timestamp>,
) -> bool {
    let mut written = legacy
        .values()
        .filter(|(by, at)| by.is_some() || *at != 0)
        .peekable();
    written.peek().is_some()
        && written.all(|(by, at)| {
            by.is_some_and(|by| seen.get(&by).is_some_and(|watermark| watermark >= at))
        })
}
