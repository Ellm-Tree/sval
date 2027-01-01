// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! The sync pass for a document that has moved to Loro (Loro sync spec,
//! "Files, and the two stores" and "The host's interface stays").
//!
//! One Loro document serves both targets of a document for as long as the
//! host holds its [`FileCopies`]. A pass turns the host's edits into Loro
//! operations by comparing the document with the one the last pass handed
//! back (the base), imports every peer's `.loro` file, and hands back what
//! Loro then holds. No clock reading decides anything here: Loro orders
//! concurrent writes by its own counters. `now` and the first time reading
//! reach only the old format's pass while the move waits, where stamps
//! still decide.
//!
//! The base is the document exactly as a pass handed it to the host, after
//! the read-path repair. The repair's moves are
//! therefore never seen as a host's edit. A move that breaks a ring stays out
//! of Loro (`engine/CLAUDE.md` rule 8): every pass repairs Loro's state
//! afresh. A node filed under a closed group goes where Loro last held that
//! group, the same place on every pass and every device, and the pass writes
//! that place into Loro ([`write_refiled`]), so the group's map can be
//! emptied.
//!
//! Each document handed back records the Loro version it was handed back at
//! ([`Document::loro_version`]), so a pass never pairs a document with a
//! base it was not handed back with. A host may hand a pass a copy, an
//! older document after a failed swap, or a document loaded from its own
//! store: the pass then takes as base Loro's state at the document's
//! version, read again from Loro's history. A document with no version, or
//! one at a version Loro does not hold, has no base, and its pass carries
//! only additions, which never bring back a node Loro holds as closed.
//!
//! Nodes marked [`crate::types::Content::local`] never enter Loro. Each pass
//! takes them out of the document before diffing and puts them back after,
//! and the profile's own file carries them beside the Loro export.
//!
//! The Loro peer id is drawn at random for each [`FileCopies`] and never
//! stored. A profile restored from a backup therefore never writes under
//! operation counters its earlier self already published.
//!
//! Each own file is a shallow snapshot trimmed to the newest version every
//! peer that is not quiet holds ([`trim_point`]), which drops closed tabs
//! from the history it keeps. A device whose peer's file was trimmed past
//! what it holds cannot import it, and rebases onto it ([`rebase`]) (Loro
//! sync spec, "Trimming, and \"deleted is gone\"").

use std::collections::{BTreeMap, BTreeSet};

use loro::{ExportMode, Frontiers, ID, LoroDoc, LoroError, VersionVector};
use sha2::{Digest, Sha256};

use crate::crypto::Key;
use crate::loro_doc;
use crate::loro_file::{self, LoroFile, OldView, SeenPeer};
use crate::store::{self, DeviceId, StorageProvider};
use crate::sync::{FileCopies, FileProblem, SyncReport, Target};
use crate::tree;
use crate::types::{Document, Error, Node, NodeId, Timestamp};

/// The Loro document a host's passes over one document share, and the base
/// its next pass diffs the host's document against.
#[derive(Debug)]
pub(crate) struct LoroState {
    doc: LoroDoc,
    /// The document's synced nodes and fields as the last pass handed them
    /// back, with the version it handed them back at
    /// ([`Document::loro_version`]). A pass uses it only for a document
    /// handed back at that version.
    base: Option<(Vec<String>, Document)>,
    /// What this device last saw of each peer's `.loro` file in the shared
    /// folder, kept in the profile's file across sessions. A peer is held
    /// here until it is quiet, whether or not its file was listed lately.
    seen: BTreeMap<DeviceId, SeenPeer>,
    /// Whether `seen` holds the profile file's record. Until it does, the
    /// folder's file is trimmed no further than it was.
    seen_loaded: bool,
    /// The closed nodes whose maps hold a value, as last read at the oplog
    /// version given: reading them decodes every map Loro holds.
    closed_values: Option<(VersionVector, Vec<NodeId>)>,
    /// The document Loro's state gave at the version given
    /// ([`decoded`]): the same operations give the same state, and decoding
    /// it parses every group of every node.
    decoded: Option<(Frontiers, Document)>,
    /// Whether each node was closed at the trim version given, as read so
    /// far, one for each [`Target`], whose passes trim to versions of their
    /// own: reading it checks out a fork. History up to a version never
    /// changes, so an answer holds for as long as the trim version does.
    closed_at_trim: [Option<(Frontiers, BTreeMap<NodeId, bool>)>; 2],
    /// What the device's old-format file showed when the document moved,
    /// from the profile's file, until a shared pass has reconciled the
    /// document with the folder ([`reconcile`]). The profile's file keeps it
    /// until then.
    old_view: Option<OldView>,
    /// The oplog version at which the document last held no old-format
    /// mark, so a pass at that version reads no node's keys for one.
    unmarked_at: Option<VersionVector>,
    /// The version this document held when a pass first found the stub due
    /// ([`crate::migrate::stub_step`]). Once the folder's file holds it, the
    /// stub is the next pass's write, so a device that publishes on every
    /// pass still leaves it.
    stub_after: Option<VersionVector>,
    /// Whether passes leave closed nodes' maps as they are: a test's
    /// control for [`clear_closed`].
    #[cfg(test)]
    pub(crate) keeps_closed_values: bool,
}

#[cfg(test)]
impl LoroState {
    /// Loro's version vector: the operations it holds, by peer.
    pub(crate) fn vv(&self) -> VersionVector {
        self.doc.oplog_vv()
    }

    /// The Loro document, history and all.
    pub(crate) fn doc(&self) -> &LoroDoc {
        &self.doc
    }
}

/// How long, in timer time, a peer's file shows no change before
/// its device stops holding back the trim of other devices' changes.
const QUIET: Timestamp = 30 * 24 * 60 * 60 * 1000;

/// How long, in timer time, a peer's file shows no change before
/// it stops bounding the trim of this device's own changes too. Its record
/// stays, for a rebase if it returns.
const GONE: Timestamp = 3 * QUIET;

/// What one target's passes last read or wrote of its `.loro` files.
#[derive(Debug, Default)]
pub(crate) struct TargetFiles {
    own: Option<OwnFile>,
    /// Each peer file imported, by path, with its sealed bytes and writer.
    /// Importing the same bytes again changes nothing, so a pass that finds
    /// them skips it.
    peers: BTreeMap<String, PeerFile>,
}

/// Changes another device sent over a direct connection
/// ([`crate::direct`]).
#[derive(Debug)]
pub(crate) struct Arrived {
    /// A Loro update.
    pub(crate) update: Vec<u8>,
    /// The version its sender held when it made the update.
    pub(crate) version: VersionVector,
}

/// What a direct connection needs of a document that may be sent on one.
pub(crate) struct Offered<'a> {
    pub(crate) doc: &'a LoroDoc,
    /// The version the profile's file holds, which is all a device may claim
    /// to hold: a crash loses the rest.
    pub(crate) written: &'a VersionVector,
    /// The version the document's history starts at.
    pub(crate) floor: VersionVector,
}

/// The document of `copies` as a direct connection may send it, or `None`
/// while it may not: before a profile pass has read or written its file, and
/// until a document that moved to Loro has reconciled with the folder, since
/// the reconcile leaves its operations behind ([`reconcile`]).
pub(crate) fn offered(copies: &FileCopies) -> Option<Offered<'_>> {
    let state = copies.loro.as_ref()?;
    if state.old_view.is_some() {
        return None;
    }
    let written = copies.profile_loro().own.as_ref()?.vv.as_ref()?;
    Some(Offered {
        doc: &state.doc,
        written,
        floor: floor_of(&state.doc),
    })
}

/// The version `loro`'s history starts at.
fn floor_of(loro: &LoroDoc) -> VersionVector {
    loro.frontiers_to_vv(&loro.shallow_since_frontiers())
        .unwrap_or_default()
}

/// Imports what direct connections brought since the last profile pass.
///
/// It runs once the host's edits are in Loro, where a peer's file is
/// imported, so an edit made here before the change arrived is concurrent
/// with it and not later than it. Changes that don't join this document's
/// history are left to the folder: a trim or a rebase on either side came
/// between their making and this pass. So are changes Loro refuses.
fn import_arrived(loro: &LoroDoc, arrived: Vec<Arrived>) -> Result<(), Error> {
    for Arrived { update, version } in arrived {
        let joins = LoroDoc::decode_import_blob_meta(&update, true)
            .is_ok_and(|meta| loro.oplog_vv().includes_vv(&meta.partial_start_vv))
            && version.includes_vv(&floor_of(loro));
        if !joins {
            continue;
        }
        match import_settling(loro, &update, &version) {
            Ok(()) | Err(Error::Loro(_)) => {}
            Err(err) => return Err(err),
        }
    }
    Ok(())
}

/// A peer's `.loro` file as a pass last imported it.
#[derive(Debug)]
struct PeerFile {
    sealed: Vec<u8>,
    writer: DeviceId,
}

/// This device's own `.loro` file in one target, as last read or written.
#[derive(Debug)]
struct OwnFile {
    sealed: Vec<u8>,
    /// The version vector of the export it holds. `None` when it could not
    /// be read from the export, so the next pass writes.
    vv: Option<VersionVector>,
    /// The version the export was trimmed at. `None` when it could not be
    /// read from the export, so the next pass writes.
    root: Option<Frontiers>,
    /// The trim version a pass last asked for that gave this export's trim,
    /// so a pass that asks for it again exports nothing to compare.
    asked: Option<Frontiers>,
    local: Vec<(NodeId, Node)>,
    seen: BTreeMap<DeviceId, SeenPeer>,
    old_view: Option<OldView>,
}

/// [`crate::sync::sync_remembering`] for a document that has moved to Loro.
///
/// Reads this device's own `.loro` file (the first pass of a session builds
/// the Loro document from it), carries the host's edits since the base into
/// Loro, imports every peer's `.loro` file, and hands back what Loro holds
/// with this device's local nodes put back, then repairs. `clamp_from`
/// reaches only [`sync_old_while_waiting`]: pulling back a stamp in Loro
/// would write the group again, and that write would beat a concurrent edit
/// this device has not seen.
///
/// The own file is written only when Loro's version vector differs from the
/// one that file holds, when its export would be trimmed at another version,
/// or, in the profile, when the local nodes differ. An idle device whose
/// peers' files have stopped changing writes nothing. An own file that exists and cannot be read is
/// reported as `own` and never overwritten: it may be the only copy of what
/// it holds. If no pass has built the Loro document yet, such a pass leaves
/// `doc` as it was.
///
/// `report.merged` counts the peer files Loro holds, this device's own file
/// when it reads, and the old-format files the bridge read
/// ([`crate::bridge`]). `changed` and `removed`
/// are against the document as it came in, and `harmed_by_clock` stays
/// empty: no clock takes part.
#[expect(clippy::too_many_arguments)]
pub(crate) fn pass<S: StorageProvider>(
    store: &S,
    key: &Key,
    device: DeviceId,
    workspace: &str,
    doc: &mut Document,
    now: Timestamp,
    target: Target,
    clamp_from: Option<Timestamp>,
    copies: &mut FileCopies,
) -> Result<SyncReport, Error> {
    let mut report = SyncReport::default();
    let own_path = store::loro_path(key, workspace, device);
    let problem = |path: &str, own: bool, device: DeviceId, err: &Error| FileProblem {
        path: path.to_string(),
        own,
        device,
        reason: err.to_string(),
        code: err.code(),
    };

    let peer = session_peer(copies)?;

    let mut opened = None;
    match store.read(&own_path) {
        Ok(sealed) => {
            let same = copies
                .loro_files(target)
                .own
                .as_ref()
                .is_some_and(|own| own.sealed == sealed);
            // A file the last pass read or wrote counts as merged, as the
            // old format counts its own file on every pass.
            report.merged += usize::from(same);
            if !same {
                match loro_file::open(key, &own_path, &sealed) {
                    Ok(file) => opened = Some((file, sealed)),
                    Err(err) => {
                        record(&mut report, problem(&own_path, true, device, &err), &err);
                        report.refused_write = true;
                    }
                }
            }
        }
        Err(Error::NotFound(_)) => {
            // A file deleted since the last pass read or wrote it is
            // written again.
            copies.loro_files(target).own = None;
            if target == Target::Profile
                && let Some(state) = copies.loro.as_mut()
            {
                state.seen_loaded = true;
            }
        }
        Err(err) => {
            report.errors.push(problem(&own_path, true, device, &err));
            report.refused_write = true;
        }
    }

    let mut state = match copies.loro.take() {
        Some(state) => state,
        None => {
            let Some((file, _)) = &opened else {
                return Ok(report);
            };
            let loro = LoroDoc::new();
            loro.set_peer_id(peer)?;
            if let Err(err) = loro.import(&file.snapshot) {
                let err = Error::from(err);
                report.errors.push(problem(&own_path, true, device, &err));
                report.refused_write = true;
                return Ok(report);
            }
            // Only the profile's file says the document has yet to meet
            // the folder.
            let old_view = match target {
                Target::Profile => file.old_view.clone(),
                Target::Shared => None,
            };
            LoroState {
                doc: loro,
                base: None,
                seen: BTreeMap::new(),
                seen_loaded: false,
                closed_values: None,
                decoded: None,
                closed_at_trim: [None, None],
                old_view,
                unmarked_at: None,
                stub_after: None,
                #[cfg(test)]
                keeps_closed_values: false,
            }
        }
    };
    let result = run(
        store,
        key,
        device,
        workspace,
        doc,
        (now, clamp_from),
        target,
        copies,
        &mut state,
        opened,
        &mut report,
    );
    copies.loro = Some(state);
    result.map(|()| report)
}

/// [`pass`] once the Loro document is in hand. `opened` is the own file when
/// this pass found it changed since the last one.
#[expect(clippy::too_many_arguments)]
fn run<S: StorageProvider>(
    store: &S,
    key: &Key,
    device: DeviceId,
    workspace: &str,
    doc: &mut Document,
    (now, clamp_from): (Timestamp, Option<Timestamp>),
    target: Target,
    copies: &mut FileCopies,
    state: &mut LoroState,
    opened: Option<(LoroFile, Vec<u8>)>,
    report: &mut SyncReport,
) -> Result<(), Error> {
    let own_path = store::loro_path(key, workspace, device);
    let before = doc.nodes.clone();

    let mut synced = doc.clone();
    let mut local = take_local(&mut synced);
    let mut file_local = Vec::new();
    let mut own_trimmed_past = None;
    // A document yet to reconcile with the folder keeps this device's own
    // file there out of its history: the reconcile reads it with the
    // other devices' files.
    let reconciling = target == Target::Shared && state.old_view.is_some();
    let opened = opened.filter(|_| !reconciling);
    if let Some((file, sealed)) = opened {
        // The import is idempotent, so the file the Loro document was built
        // from imports again as nothing. A file that fails to import is kept
        // out of `copies`, so every pass reads it again and refuses to write.
        // One trimmed past what this document holds, written by an earlier
        // session that went further, is rebased onto once the host's edits
        // are in Loro, so the rebase carries them.
        let imported = if holds_root(&state.doc, &file.snapshot) {
            import_settling(&state.doc, &file.snapshot, &file.vv)
        } else {
            own_trimmed_past = Some(file.snapshot.clone());
            Ok(())
        };
        if let Err(err) = imported {
            report.errors.push(FileProblem {
                path: own_path.clone(),
                own: true,
                device,
                reason: err.to_string(),
                code: err.code(),
            });
            report.refused_write = true;
        } else {
            report.merged += 1;
            if target == Target::Profile {
                file_local.clone_from(&file.local);
                // What this session saw already is newer than the file.
                for (peer, seen) in &file.seen {
                    state.seen.entry(*peer).or_insert_with(|| seen.clone());
                }
                state.seen_loaded = true;
            }
            let meta = LoroDoc::decode_import_blob_meta(&file.snapshot, false).ok();
            copies.loro_files(target).own = Some(OwnFile {
                sealed,
                vv: meta.as_ref().map(|meta| meta.partial_end_vv.clone()),
                root: meta.map(|meta| meta.start_frontiers),
                asked: None,
                local: file.local,
                seen: file.seen,
                old_view: file.old_view,
            });
        }
    }

    let base = base_for(state, doc);
    if base.is_none() {
        for (id, node) in file_local {
            local.entry(id).or_insert(node);
        }
    }
    loro_doc::apply_local(&state.doc, base.as_ref(), &synced)?;
    // From here Loro holds the host's edits, at a version `doc` does not
    // name until `settle`. A pass that fails before then leaves `doc` at its
    // version, and the next pass reads that version back from history: the
    // host's edits then set values Loro already holds, which writes nothing.
    state.base = Some((version_of(&state.doc.oplog_frontiers()), synced));

    if target == Target::Profile {
        let arrived = std::mem::take(&mut copies.arrived);
        if state.old_view.is_none() {
            import_arrived(&state.doc, arrived)?;
        }
    }

    // The first shared pass of a moved document backs up the folder's
    // `.json` file, as the profile's was, and the next reconciles. A pass
    // that cannot read this device's own file there does neither, so the
    // reconcile never runs without what that file holds.
    let publishes = !reconciling
        || (!report.refused_write
            && match gather(store, key, device, workspace, copies, state, report)? {
                // Until every listed file reads, the backup waits too, so
                // each pass runs the old format's.
                None => {
                    sync_old_while_waiting(
                        store,
                        key,
                        device,
                        workspace,
                        doc,
                        (now, clamp_from),
                        target,
                        copies,
                        state,
                        report,
                    )?;
                    false
                }
                Some(onto) => match crate::migrate::backup(store, key, workspace, device)? {
                    Some((path, bytes)) => {
                        store.write(&path, &bytes)?;
                        false
                    }
                    None => {
                        reconcile(copies, state, onto)?;
                        true
                    }
                },
            });
    let others = if publishes {
        import_peers(
            store,
            key,
            device,
            workspace,
            target,
            copies,
            state,
            own_trimmed_past.as_deref(),
            !report.refused_write,
            report,
        )?
    } else {
        false
    };
    if publishes && target == Target::Shared {
        let peer = copies.peer.unwrap_or_default();
        let peers = (peer, rebased_peer(peer, b"bridge"));
        report.merged += crate::bridge::pass(
            store, key, device, workspace, &state.doc, peers, copies, report,
        )?;
    }

    // `doc` is still the host's: a local node in it is none Loro holds.
    if loro_doc::mend_cleared(&state.doc, doc)? {
        state.doc.commit();
    }
    let merged = decoded(state)?;
    doc.nodes = merged.nodes;
    doc.extra = merged.extra;
    // Only this device's profile copy can mark a node as staying here, and
    // that copy keeps such nodes out of Loro.
    for node in doc.nodes.values_mut() {
        node.content.local = false;
    }
    doc.nodes.extend(local);
    settle(state, doc);

    // Read before the repair, which files each node out from under its
    // closed group.
    let placing = closed_parents(&state.doc, doc);
    let unrepaired = synced_part(doc);
    report.repaired = tree::repair_unreachable_ancestry_knowing(doc, &places_of(&placing));
    write_refiled(&state.doc, &unrepaired, doc, &placing)?;
    (report.changed, report.written) = doc
        .nodes
        .iter()
        .filter(|(id, node)| before.get(id) != Some(node))
        .map(|(id, node)| (*id, node.written_groups(before.get(id))))
        .unzip();
    report.removed = before
        .keys()
        .filter(|id| !doc.nodes.contains_key(id))
        .copied()
        .collect();
    settle(state, doc);
    if !publishes {
        return Ok(());
    }
    if target == Target::Shared
        && !reconciling
        && prune_marks(store, key, device, workspace, state)?
    {
        settle(state, doc);
    }
    if target == Target::Shared {
        let backup = store::premigration_path(key, workspace, device);
        let listed = store
            .list(&format!("{}/", store::workspace_dir(key, workspace)))?
            .contains(&backup);
        if listed && !store::holds_old_devices(store, key, device, workspace)? {
            report.stale_backups.push(backup);
        }
    }

    let local = match target {
        Target::Profile => doc
            .nodes
            .iter()
            .filter(|(_, node)| node.content.local)
            .map(|(id, node)| (*id, node.clone()))
            .collect(),
        Target::Shared => Vec::new(),
    };
    let copies_timer_now = copies.timer_now;
    // With no other device's entry of any kind in the folder and no peer
    // ever seen, or with no folder at all whatever peers it once had,
    // nothing holds the trim back. A folder that comes back holds peers'
    // files from beside this trim, and their devices rebase onto it.
    let alone = state.seen_loaded
        && match target {
            Target::Shared => state.seen.is_empty() && !others,
            Target::Profile => copies.shared_folder == Some(false),
        };
    // The profile's file is trimmed as far as the folder's, and no
    // further: a device started again from it then holds every version the
    // devices that took the folder's file were trimmed or rebased to.
    let (peers, published) = match target {
        Target::Shared if state.seen_loaded => {
            let peers = state.seen.values();
            let peers = peers.map(|seen| (seen.vv.clone(), seen.changed_at));
            (Some(peers.collect::<Vec<_>>()), None)
        }
        Target::Shared => (None, None),
        Target::Profile => {
            let own = copies.loro_files(Target::Shared).own.as_ref();
            (None, own.and_then(|own| own.root.clone()))
        }
    };
    let seen = match target {
        Target::Profile => state.seen.clone(),
        Target::Shared => BTreeMap::new(),
    };
    let files = copies.loro_files(target);
    let held = files.own.as_ref().and_then(|own| own.root.as_ref());
    let asked = if alone {
        state.doc.oplog_frontiers()
    } else {
        trim_root(
            &state.doc,
            peers.as_deref(),
            [held, published.as_ref()],
            copies_timer_now,
        )
    };
    let peers_held = alone || state.seen_loaded;
    if peers_held && clear_closed(state, target, &asked, &placing, copies_timer_now)? {
        settle(state, doc);
    }
    let old_view = match target {
        Target::Profile => state.old_view.clone(),
        Target::Shared => None,
    };
    let vv = state.doc.oplog_vv();
    let same = |own: &&mut OwnFile| {
        own.vv.as_ref() == Some(&vv)
            && own.local == local
            && own.seen == seen
            && own.old_view == old_view
    };
    if report.refused_write {
        return Ok(());
    }
    // The stub is the pass's one write, so it waits until the folder's file
    // holds what this document held when the stub first came due: a change
    // made in Loro reaches the other Loro devices first, and a device that
    // publishes on every pass still leaves it.
    if target == Target::Shared
        && let Some((path, bytes)) = crate::migrate::stub_step(store, key, workspace, device)?
    {
        let due = state.stub_after.get_or_insert_with(|| vv.clone());
        let published = files.own.as_ref().and_then(|own| own.vv.as_ref());
        if published.is_some_and(|held| held.includes_vv(due)) {
            store.write(&path, &bytes)?;
            return Ok(());
        }
    }
    if files
        .own
        .as_mut()
        .filter(same)
        .is_some_and(|own| own.asked.as_ref() == Some(&asked))
    {
        return Ok(());
    }
    // Loro trims to the newest version at or before the one asked for that
    // every operation it keeps is before or after, so a new trim point may
    // leave the export's own trim where it was.
    let mode = if asked.is_empty() {
        ExportMode::Snapshot
    } else {
        ExportMode::shallow_snapshot(&asked)
    };
    let snapshot = state.doc.export(mode).map_err(LoroError::from)?;
    let root = root_of(&snapshot);
    if let Some(own) = files
        .own
        .as_mut()
        .filter(same)
        .filter(|own| own.root == root)
    {
        own.asked = Some(asked);
        return Ok(());
    }
    let file = LoroFile {
        snapshot,
        local,
        vv: vv.clone(),
        seen,
        old_view,
    };
    let sealed = loro_file::seal(key, &own_path, &file)?;
    store.write(&own_path, &sealed)?;
    files.own = Some(OwnFile {
        sealed,
        vv: Some(vv),
        root,
        asked: Some(asked),
        local: file.local,
        seen: file.seen,
        old_view: file.old_view,
    });
    Ok(())
}

/// The Loro peer this session's edits go under, drawn at random the first
/// time and kept in `copies`.
pub(crate) fn session_peer(copies: &mut FileCopies) -> Result<u64, Error> {
    if let Some(peer) = copies.peer {
        return Ok(peer);
    }
    let peer = u64::from_le_bytes(crate::crypto::random_bytes()?);
    copies.peer = Some(peer);
    Ok(peer)
}

/// Starts the Loro document of a document with no data in either format
/// ([`crate::migrate::born_in_loro`]), empty, under the session's peer, for
/// the passes that follow. It has no old view, so it never reconciles.
pub(crate) fn begin(copies: &mut FileCopies) -> Result<(), Error> {
    let peer = session_peer(copies)?;
    let doc = LoroDoc::new();
    doc.set_peer_id(peer)?;
    copies.loro = Some(LoroState {
        doc,
        base: None,
        seen: BTreeMap::new(),
        seen_loaded: false,
        closed_values: None,
        decoded: None,
        closed_at_trim: [None, None],
        old_view: None,
        unmarked_at: None,
        stub_after: None,
        #[cfg(test)]
        keeps_closed_values: false,
    });
    Ok(())
}

/// Takes up the Loro document a migration's commit wrote to the profile as
/// `file`, sealed as `sealed`, for the passes that follow, and pairs `doc`
/// with it as their base, so an edit the host makes before the next pass
/// reaches Loro as an edit.
pub(crate) fn adopt(
    copies: &mut FileCopies,
    loro: LoroDoc,
    doc: &mut Document,
    sealed: Vec<u8>,
    file: LoroFile,
) {
    let mut state = LoroState {
        doc: loro,
        base: None,
        seen: file.seen.clone(),
        seen_loaded: true,
        closed_values: None,
        decoded: None,
        closed_at_trim: [None, None],
        old_view: file.old_view.clone(),
        unmarked_at: None,
        stub_after: None,
        #[cfg(test)]
        keeps_closed_values: false,
    };
    settle(&mut state, doc);
    copies.loro_files(Target::Profile).own = Some(OwnFile {
        sealed,
        vv: Some(file.vv),
        root: root_of(&file.snapshot),
        asked: None,
        local: file.local,
        seen: file.seen,
        old_view: file.old_view,
    });
    copies.loro = Some(state);
}

/// A fresh document holding this device's own `.loro` file in the folder
/// and every other device's, for [`reconcile`], or `None` while one of them
/// fails to read, open or import: one missing from the decisions could hold
/// a close the carried values would outrank. The pass then reports what
/// failed, and the document waits for a later pass with its old view kept.
/// Each file that opens counts, in `seen`, as its device's file changing
/// when its version did.
///
/// The fresh document's peer is the one that follows the seed's, so what
/// settling the imports writes is no seed's.
fn gather<S: StorageProvider>(
    store: &S,
    key: &Key,
    device: DeviceId,
    workspace: &str,
    copies: &FileCopies,
    state: &mut LoroState,
    report: &mut SyncReport,
) -> Result<Option<LoroDoc>, Error> {
    let problem = |path: &str, writer: DeviceId, err: &Error| FileProblem {
        path: path.to_string(),
        own: writer == device,
        device: writer,
        reason: err.to_string(),
        code: err.code(),
    };
    let now = copies.timer_now;
    let mut files = Vec::new();
    let mut failed = Vec::new();
    // The folder's own file is what an earlier session published there.
    let own_path = store::loro_path(key, workspace, device);
    match store.read(&own_path) {
        Ok(sealed) => files.push((own_path, device, sealed)),
        Err(Error::NotFound(_)) => {}
        Err(err) => failed.push((own_path, device, None, err)),
    }
    for (path, writer) in store::peer_loro_files(store, key, device, workspace)? {
        match store.read(&path) {
            Ok(sealed) => files.push((path, writer, sealed)),
            Err(err) => failed.push((path, writer, None, err)),
        }
    }
    let mut readable = Vec::new();
    for (path, writer, sealed) in files {
        let sealed_for = store::loro_path(key, workspace, writer);
        match loro_file::open(key, &sealed_for, &sealed) {
            Ok(file) => readable.push((path, writer, sealed, file)),
            Err(err) => failed.push((path, writer, Some(sealed), err)),
        }
    }
    let peer = rebased_peer(copies.peer.unwrap_or_default(), b"after the seed");
    let (onto, mut opened, unimported) = import_together(&readable, peer)?;
    // A file that imports on its own holds a history beside another file's
    // trim, which no order of these files joins. It holds nothing back: once
    // the move goes on, the folder's pass rebases onto it, or waits for its
    // writer to rebase, as for a file that arrives after the move.
    failed.extend(unimported.into_iter().filter(|(path, ..)| {
        !readable
            .iter()
            .any(|(at, .., file)| at == path && imports_alone(file))
    }));
    opened.retain(|(_, writer, ..)| *writer != device);
    note_seen(&mut state.seen, &opened, now);
    let mut blocked = false;
    for (path, writer, _, err) in failed {
        record(report, problem(&path, writer, &err), &err);
        blocked = true;
    }
    Ok((!blocked).then_some(onto))
}

/// Whether `file` imports into a document of its own.
fn imports_alone(file: &LoroFile) -> bool {
    LoroDoc::new().import(&file.snapshot).is_ok()
}

/// A file [`gather`] opened: its path, its writer, its bytes and what it
/// holds.
type Gathered = (String, DeviceId, Vec<u8>, LoroFile);

/// A file [`gather`] could not take, with why.
type Unimported = (String, DeviceId, Option<Vec<u8>>, Error);

/// A fresh document under `peer` that imports every file of `files` it
/// can, with the files it imported and those it could not.
///
/// Files trimmed at different versions import in some orders and not in
/// others: a file trimmed at a version imports into a document that holds
/// that version, and a file trimmed earlier does not import into one that
/// starts at a later trim. So when the files fail in the order they came
/// in, each is tried as the first, and the rest follow as the document
/// comes to hold each one's trim. The first order that imports every file
/// stands, or else the order they came in.
fn import_together(
    files: &[Gathered],
    peer: u64,
) -> Result<(LoroDoc, Vec<Gathered>, Vec<Unimported>), Error> {
    let attempt = |first: usize| -> Result<(LoroDoc, Vec<Gathered>, Vec<Unimported>), Error> {
        let onto = LoroDoc::new();
        onto.set_peer_id(peer)?;
        let mut pending: Vec<&Gathered> = files.iter().collect();
        let mut next = (first < pending.len()).then(|| pending.remove(first));
        let mut opened = Vec::new();
        let mut unimported = Vec::new();
        while let Some((path, writer, sealed, file)) = next.cloned() {
            match import_settling(&onto, &file.snapshot, &file.vv) {
                Ok(()) => opened.push((path, writer, sealed, file)),
                Err(err) => unimported.push((path, writer, Some(sealed), err)),
            }
            let at = pending
                .iter()
                .position(|(.., file)| holds_root(&onto, &file.snapshot))
                .unwrap_or(0);
            next = (!pending.is_empty()).then(|| pending.remove(at));
        }
        Ok((onto, opened, unimported))
    };
    let as_listed = attempt(0)?;
    if as_listed.2.is_empty() {
        return Ok(as_listed);
    }
    for first in 1..files.len() {
        let tried = attempt(first)?;
        if tried.2.is_empty() {
            return Ok(tried);
        }
    }
    Ok(as_listed)
}

/// Carries this device's view onto `onto`, the document [`gather`] built
/// from every Loro file in the folder ([`crate::migrate::reconcile`]), with
/// the old view of every device that has moved, which each document records
/// beside its seed, and takes it up. The document's own operations, the
/// profile's seed among them, are left behind, so none of them is ever
/// published.
///
/// What it carries is written under a peer of its own, recorded in the
/// document as a seed, and later operations under another
/// ([`crate::migrate::settle_seeds`]).
fn reconcile(copies: &mut FileCopies, state: &mut LoroState, onto: LoroDoc) -> Result<(), Error> {
    let Some(old_view) = state.old_view.clone() else {
        return Ok(());
    };
    let base = copies.peer.unwrap_or_default();
    let seed = rebased_peer(base, b"seed");
    let after = rebased_peer(base, b"after the seed");
    let mut views: Vec<OldView> = loro_doc::views(&onto).into_values().collect();
    views.push(old_view.clone());
    onto.set_peer_id(seed)?;
    crate::migrate::reconcile(&state.doc, &views, &old_view, &onto, after)?;
    copies.peer = Some(after);
    state.old_view = None;
    state.doc = onto;
    state.decoded = None;
    state.base = None;
    state.closed_values = None;
    state.unmarked_at = None;
    state.closed_at_trim = [None, None];
    Ok(())
}

/// The folder's pass for a document whose reconcile waits on a file: the
/// old format's, over this device's `.json` and every device's still on it,
/// as before the update, so the device keeps syncing with them. What it
/// brings is written into Loro as the old format gave it, with its
/// old-format stamps in `legacy`, and the old view takes the watermarks and
/// node ids it reached, so the reconcile weighs it as old-format data.
/// `clamp_from` pulls back this device's stamps there, as on any old-format
/// pass ([`crate::sync::sync_remembering`]).
#[expect(clippy::too_many_arguments)]
fn sync_old_while_waiting<S: StorageProvider>(
    store: &S,
    key: &Key,
    device: DeviceId,
    workspace: &str,
    doc: &mut Document,
    (now, clamp_from): (Timestamp, Option<Timestamp>),
    target: Target,
    copies: &mut FileCopies,
    state: &mut LoroState,
    report: &mut SyncReport,
) -> Result<(), Error> {
    // The document Loro hands back carries no old-format bookkeeping, so a
    // session that starts while the move waits takes it from the old view,
    // which the last old-format pass left there. Without its watermarks the
    // absence rule reads every node a peer's file holds as news, and a
    // close this device made before the move comes back.
    if let Some(view) = &state.old_view {
        for (writer, at) in &view.seen {
            let mark = doc.seen.entry(*writer).or_default();
            *mark = (*mark).max(*at);
        }
    }
    let before = synced_part(doc);
    let version = doc.loro_version.take();
    let old = crate::sync::old_pass(
        store, key, device, workspace, doc, now, target, clamp_from, copies, true,
    );
    doc.loro_version = version;
    let old = old?;
    report.errors.extend(old.errors);
    report.schema_too_new.extend(old.schema_too_new);
    report.merged += old.merged;
    loro_doc::absorb_old(&state.doc, &before, &synced_part(doc))?;
    state.doc.commit();
    if let Some(view) = &mut state.old_view {
        let reached = crate::migrate::view_of(doc);
        view.seen = reached.seen;
        view.ids.extend(reached.ids);
    }
    Ok(())
}

/// Deletes the document's old-format marks once no device can still need
/// them, and says whether it deleted any. A mark tells the bridge and an old
/// device's reconcile which values an old-format file gave, so it is kept
/// while the folder lists a file in the old format, and while a device the
/// marks name has no file listed, since it may still bring one. This
/// device's own `.json` file counts too, until the stub replaces it:
/// deleting the marks is an operation, which would put off the stub's write
/// and with it the `.loro` file a close made meanwhile goes out in.
fn prune_marks<S: StorageProvider>(
    store: &S,
    key: &Key,
    device: DeviceId,
    workspace: &str,
    state: &mut LoroState,
) -> Result<bool, Error> {
    let vv = state.doc.oplog_vv();
    if state.unmarked_at.as_ref() == Some(&vv)
        || store::holds_old_devices(store, key, device, workspace)?
        || store
            .read(&store::device_path(key, workspace, device))
            .is_ok_and(|sealed| !crate::crypto::is_loro_format(&sealed))
    {
        return Ok(false);
    }
    let Some(writers) = loro_doc::marked_writers(&state.doc) else {
        state.unmarked_at = Some(vv);
        return Ok(false);
    };
    let listed: BTreeSet<DeviceId> = store::peer_files(store, key, device, workspace)?
        .into_iter()
        .chain(store::peer_loro_files(store, key, device, workspace)?)
        .map(|(_, writer)| writer)
        .collect();
    if writers
        .iter()
        .any(|writer| *writer != device && !listed.contains(writer))
    {
        return Ok(false);
    }
    loro_doc::drop_marks(&state.doc)?;
    state.doc.commit();
    state.unmarked_at = Some(state.doc.oplog_vv());
    Ok(true)
}

/// Imports every peer's `.loro` file in `store` into the Loro document.
///
/// When a file was trimmed past what this device holds, Loro would refuse
/// it, so the document first rebases onto it ([`rebase`]) under a new peer
/// id, then imports every peer file again, the ones unchanged since the
/// last pass included: their operations were left behind with the old
/// document. `own` is this device's own export when it was trimmed past
/// what the document holds, and is rebased onto first.
///
/// With `rebases` false, because this device's own file failed to read,
/// open or import, the document rebases onto nothing, and a file that needs
/// it waits. A rebase drops the history the document held below the file's
/// trim. The own file may hold operations of this device's earlier
/// sessions that only that history joins to, which would then never
/// import. A pass never writes over an own file that does not import, so
/// the device would publish nothing until its host set the file aside.
///
/// Returns whether the shared folder holds any other device's entry.
#[expect(clippy::too_many_arguments)]
fn import_peers<S: StorageProvider>(
    store: &S,
    key: &Key,
    device: DeviceId,
    workspace: &str,
    target: Target,
    copies: &mut FileCopies,
    state: &mut LoroState,
    own: Option<&[u8]>,
    rebases: bool,
    report: &mut SyncReport,
) -> Result<bool, Error> {
    let files = copies.loro_files(target);
    let mut remembered = std::mem::take(&mut files.peers);
    let mut kept = BTreeMap::new();
    let mut fresh = Vec::new();
    let others = target == Target::Shared
        && store::holds_others(store, &store::workspace_dir(key, workspace), device)?;
    for (path, writer) in store::peer_loro_files(store, key, device, workspace)? {
        let peer_problem = |err: &Error| FileProblem {
            path: path.clone(),
            own: false,
            device: writer,
            reason: err.to_string(),
            code: err.code(),
        };
        let held = remembered.remove(&path);
        let sealed = match store.read(&path) {
            Ok(bytes) => bytes,
            Err(err) => {
                report.errors.push(peer_problem(&err));
                files.peers.extend(held.map(|held| (path, held)));
                continue;
            }
        };
        if let Some(held) = held {
            if held.sealed == sealed {
                kept.insert(path, held);
                continue;
            }
            files.peers.insert(path.clone(), held);
        }
        let sealed_for = store::loro_path(key, workspace, writer);
        match loro_file::open(key, &sealed_for, &sealed) {
            Ok(file) => fresh.push((path, writer, sealed, file)),
            Err(err) => record(report, peer_problem(&err), &err),
        }
    }
    if target == Target::Shared {
        note_seen(&mut state.seen, &fresh, copies.timer_now);
    }

    // A rebase onto one file may leave another the document held unheld,
    // so each file is rebased onto at most once, which ends the loop.
    let mut onto = own.map(|own| {
        (
            own.to_vec(),
            store::loro_path(key, workspace, device),
            device,
        )
    });
    let mut rebased_onto: Vec<String> = Vec::new();
    // The version a rebase carries this device's changes up to, when it is
    // not the document's head.
    let mut head = None;
    loop {
        loop {
            let next = fresh
                .iter()
                .find(|(path, .., file)| {
                    rebases
                        && !rebased_onto.contains(path)
                        && !holds_root(&state.doc, &file.snapshot)
                })
                .map(|(path, writer, _, file)| (file.snapshot.clone(), path.clone(), *writer));
            let Some((snapshot, path, writer)) = onto.take().or(next) else {
                break;
            };
            rebased_onto.push(path.clone());
            let peer = rebased_peer(copies.peer.unwrap_or_default(), &snapshot);
            let head = head.take().unwrap_or_else(|| state.doc.oplog_frontiers());
            if let Rebased::CarriedValues { left } = rebase(state, &snapshot, peer, &head)? {
                report.errors.push(FileProblem {
                    path,
                    own: writer == device,
                    device: writer,
                    reason: format!(
                        "rebased onto a file that shares no version with this \
                         device's history: tabs only this device held were \
                         carried over, and {left} held differently by both kept \
                         the other device's values"
                    ),
                    code: "carried_values",
                });
            }
            copies.peer = Some(peer);
            for (path, held) in std::mem::take(&mut kept) {
                let sealed_for = store::loro_path(key, workspace, held.writer);
                let file = loro_file::open(key, &sealed_for, &held.sealed)?;
                fresh.push((path, held.writer, held.sealed, file));
            }
        }

        // A file that holds this document's own trim, but also changes made
        // beside it, is one Loro cannot import here: the document rebases
        // onto it, as that file's device holds everything it trimmed. A file
        // that does not hold the trim waits for its device to rebase.
        let floor = floor_of(&state.doc);
        let before_imports = state.doc.oplog_frontiers();
        let mut outcomes = Vec::new();
        for (path, writer, _, file) in &fresh {
            let outcome = match import_settling(&state.doc, &file.snapshot, &file.vv) {
                Ok(()) => Ok(()),
                Err(Error::Loro(err)) => Err(err),
                Err(err) => return Err(err),
            };
            let outcome = match outcome {
                Ok(()) => Ok(()),
                Err(LoroError::ImportUpdatesThatDependsOnOutdatedVersion)
                    if rebases && !rebased_onto.contains(path) && file.vv.includes_vv(&floor) =>
                {
                    // The files this loop imported first hold peers'
                    // changes, which the rebase must not make this
                    // device's: it carries only what came before them.
                    onto = Some((file.snapshot.clone(), path.clone(), *writer));
                    head = Some(before_imports);
                    break;
                }
                Err(err) => Err(err),
            };
            outcomes.push(outcome);
        }
        if onto.is_some() {
            continue;
        }

        let files = copies.loro_files(target);
        report.merged += kept.len();
        files.peers.extend(kept);
        for ((path, writer, sealed, _), outcome) in fresh.into_iter().zip(outcomes) {
            let problem = |code: &'static str, reason: String| FileProblem {
                path: path.clone(),
                own: false,
                device: writer,
                reason,
                code,
            };
            match outcome {
                Ok(()) => {
                    files.peers.insert(path, PeerFile { sealed, writer });
                    report.merged += 1;
                }
                // The entry it had stays, so the next pass reads it again.
                Err(LoroError::ImportUpdatesThatDependsOnOutdatedVersion) => {
                    report.errors.push(problem(
                        "waits_for_rebase",
                        "holds changes made beside this device's trimmed \
                         history: it imports once its device rebases"
                            .to_string(),
                    ));
                }
                Err(err) => {
                    let err = Error::from(err);
                    record(report, problem(err.code(), err.to_string()), &err);
                }
            }
        }
        break;
    }
    Ok(others)
}

/// Imports `bytes`, a Loro export its device made at `version`, into `loro`,
/// then settles what a migration's seed won
/// over a version that never saw it ([`crate::migrate::settle_seeds`]), and
/// when the import brought a moved device's old view, runs every old view's
/// absence rule ([`crate::migrate::apply_views`]). An import that brings
/// nothing new settles nothing: it was settled when it first came.
fn import_settling(loro: &LoroDoc, bytes: &[u8], version: &VersionVector) -> Result<(), Error> {
    let before = loro.oplog_frontiers();
    let before_vv = loro.oplog_vv();
    let known = loro_doc::views(loro);
    loro.import(bytes)?;
    if loro.oplog_vv() != before_vv {
        crate::migrate::settle_seeds(loro, &before, &before_vv, version)?;
        apply_new_views(loro, &[known])?;
    }
    Ok(())
}

/// Runs every old view `loro` records through its absence rule
/// ([`crate::migrate::apply_views`]) when they differ from those of any of
/// `sources`, the histories `loro` was just built from. A view one history
/// lacked may close a node the other added, and a view is applied where
/// the history that lacked it meets it, on every path that brings the two
/// together.
fn apply_new_views(loro: &LoroDoc, sources: &[BTreeMap<u64, OldView>]) -> Result<(), Error> {
    let views = loro_doc::views(loro);
    if sources.iter().any(|held| *held != views) {
        crate::migrate::apply_views(loro, views.values())?;
    }
    Ok(())
}

/// Whether `loro` holds the version `snapshot` was trimmed at, which Loro
/// needs to import it. An export it cannot read the version from is
/// imported, and fails there.
fn holds_root(loro: &LoroDoc, snapshot: &[u8]) -> bool {
    let vv = loro.oplog_vv();
    root_of(snapshot).is_none_or(|root| root.iter().all(|id| vv.includes_id(id)))
}

/// The version the export `snapshot` was trimmed at, or `None` when it
/// cannot be read.
fn root_of(snapshot: &[u8]) -> Option<Frontiers> {
    LoroDoc::decode_import_blob_meta(snapshot, false)
        .ok()
        .map(|meta| meta.start_frontiers)
}

/// How [`rebase`] carried this device's changes.
#[derive(Debug, PartialEq)]
enum Rebased {
    /// As the operations made since the newest version both histories hold.
    Operations,
    /// Also as the nodes this device holds and the peer's history lacks,
    /// because this device's history starts past every version the peer's
    /// holds. `left` nodes both held differently keep the peer's values.
    CarriedValues { left: usize },
}

/// Replaces the Loro document with `onto`'s export, under `peer`, with this
/// device's changes up to `head`, a version of the document, applied on
/// top: its opens, edits and closes since the newest version both hold,
/// made again as new operations.
///
/// The document holds no history before its own trim. When the version both
/// hold is older than that, the changes between are in no history this
/// device has, and no clock may say whose value is newer. So the peer's
/// history stands wherever it holds a node, and this device carries over
/// the nodes it holds and the peer's history lacks, unless that history
/// closed them. A node this device holds as closed is closed there too,
/// since a close beats a concurrent edit: a restore closed again can be
/// restored again, and a closed tab coming back is what trimming exists to
/// prevent.
///
/// A new peer id, because the old one's counters are already in the peer's
/// history. The base is dropped, since the versions it was paired with
/// belong to the old document; the next pass takes its base from the new
/// document's history, at the document's version, if it holds it.
fn rebase(
    state: &mut LoroState,
    onto: &[u8],
    peer: u64,
    head: &Frontiers,
) -> Result<Rebased, Error> {
    let fresh = LoroDoc::new();
    fresh.set_peer_id(peer)?;
    fresh.import(onto)?;
    let old = &state.doc;
    let sources = [loro_doc::views(old), loro_doc::views(&fresh)];
    let fresh_vv = fresh.oplog_vv();
    // Where the file's trim precedes every operation this document holds
    // beyond it, those operations import onto the file as they are, under
    // their own ids, and keep their place in Loro's order: an add that
    // came before a close, wherever either travelled, stays before it.
    if let Some(imported) = import_own_history(old, &fresh, &fresh_vv) {
        crate::migrate::settle_seeds(
            &imported,
            &fresh.oplog_frontiers(),
            &fresh_vv,
            &old.oplog_vv(),
        )?;
        apply_new_views(&imported, &sources)?;
        imported.set_peer_id(peer)?;
        state.doc = imported;
        state.decoded = None;
        state.base = None;
        state.closed_values = None;
        state.unmarked_at = None;
        state.stub_after = None;
        state.closed_at_trim = [None, None];
        return Ok(Rebased::Operations);
    }
    let head_vv = old.frontiers_to_vv(head).unwrap_or_else(|| old.oplog_vv());
    let mut shared = head_vv.intersection(&fresh_vv);
    let floor = old
        .frontiers_to_vv(&old.shallow_since_frontiers())
        .unwrap_or_default();
    let rebased = if shared.includes_vv(&floor) {
        Rebased::Operations
    } else {
        let ours_at_head = old.fork();
        ours_at_head.checkout(head)?;
        let ours = loro_doc::to_document(&ours_at_head)?;
        let held = loro_doc::to_document(&fresh)?;
        let mut carried = held.clone();
        let mut left = 0;
        let mut adds = Vec::new();
        for (id, node) in ours.nodes {
            match held.nodes.get(&id) {
                Some(theirs) => left += usize::from(*theirs != node),
                // `write_raw` writes nothing to a node the peer's history
                // closed.
                None => adds.push(id),
            }
        }
        for (key, value) in ours.extra {
            carried.extra.entry(key).or_insert(value);
        }
        loro_doc::apply_local(&fresh, Some(&held), &carried)?;
        // A carried node keeps every value it holds, its old-format stamps
        // and marks among them, and a view only this device recorded is
        // kept, so the absence rule weighs both as before the rebase.
        for id in adds {
            let values = loro_doc::raw_values(&ours_at_head, id).unwrap_or_default();
            loro_doc::write_raw(&fresh, id, &values)?;
        }
        let held_views = loro_doc::views(&fresh);
        for (seed, view) in loro_doc::views(&ours_at_head) {
            if !held_views.contains_key(&seed) {
                loro_doc::record_view(&fresh, seed, &view)?;
            }
        }
        fresh.commit();
        for id in held.nodes.keys() {
            if loro_doc::is_closed(&ours_at_head, *id) {
                loro_doc::close_node(&fresh, *id)?;
            }
        }
        Rebased::CarriedValues { left }
    };
    shared.merge(&floor);
    let mut diff = old.diff(&old.vv_to_frontiers(&shared), head)?;
    // A node this device created that the file rebased onto also holds is
    // one map in both. Applied as its full state, the replay would empty
    // the map of every key only the file wrote, the marks of its
    // old-format values among them, so each map takes this device's keys
    // as changes.
    diff.set_full_state(false);
    fresh.apply_diff(diff)?;
    fresh.commit();
    // The replay is no import, and adds again, under a peer that is no
    // seed's, a node a view the file records closes.
    apply_new_views(&fresh, &sources)?;
    state.doc = fresh;
    state.decoded = None;
    state.base = None;
    state.closed_values = None;
    state.unmarked_at = None;
    // The replay writes this device's operations again under a new peer,
    // so the version the stub waited for is one no file will hold.
    state.stub_after = None;
    state.closed_at_trim = [None, None];
    Ok(rebased)
}

/// `fresh` with every operation of `old` it lacks imported, or `None` when
/// Loro cannot import them there: some of them build on history `fresh`'s
/// trim dropped, or `old` no longer holds what `fresh` lacks.
fn import_own_history(old: &LoroDoc, fresh: &LoroDoc, fresh_vv: &VersionVector) -> Option<LoroDoc> {
    let updates = old.export(ExportMode::updates(fresh_vv)).ok()?;
    let imported = fresh.fork();
    imported.import(&updates).ok()?;
    imported
        .oplog_vv()
        .includes_vv(&old.oplog_vv())
        .then_some(imported)
}

/// Records what each peer file in `fresh` shows its device holds. A version
/// that changed takes `timer_now` as the time it changed; one never timed
/// takes it as the time it was first seen with a time.
fn note_seen(
    seen: &mut BTreeMap<DeviceId, SeenPeer>,
    fresh: &[(String, DeviceId, Vec<u8>, LoroFile)],
    timer_now: Option<Timestamp>,
) {
    for (_, writer, _, file) in fresh {
        let changed = seen.get(writer).is_none_or(|was| was.vv != file.vv);
        if changed {
            let peer = SeenPeer {
                vv: file.vv.clone(),
                changed_at: timer_now,
            };
            seen.insert(*writer, peer);
        }
    }
    for peer in seen.values_mut() {
        peer.changed_at = peer.changed_at.or(timer_now);
    }
}

/// The peer id a document under `peer` takes when it rebases onto
/// `snapshot`. Derived from the session's random peer, so it is as
/// unpredictable, and the same in every run of a test that pins the peer.
fn rebased_peer(peer: u64, snapshot: &[u8]) -> u64 {
    let digest = Sha256::new()
        .chain_update(peer.to_le_bytes())
        .chain_update(snapshot)
        .finalize();
    let mut bytes = [0; 8];
    bytes.copy_from_slice(&digest[..8]);
    u64::from_le_bytes(bytes)
}

/// The version a device holding `own` trims its file to.
///
/// Each peer is given as the version its file last showed and the timer
/// time that version last changed at. A peer is quiet once `now`, the
/// timer time, is [`QUIET`] past that. Without both times it is
/// not, so no device's clock, and no time a file states, makes a peer quiet.
///
/// The trim is what this device and every peer that is not quiet hold, and
/// within what some peer not yet [`GONE`] was seen to hold: a quiet peer
/// stops holding back other devices' changes, and this device's own, which
/// no such peer has shown it holds, stay. Once every peer is gone, nothing
/// bounds this device's own changes. With no peers at all, nothing is
/// trimmed: the caller decides when a device is alone.
pub(crate) fn trim_point(
    own: &VersionVector,
    peers: &[(VersionVector, Option<Timestamp>)],
    now: Option<Timestamp>,
) -> VersionVector {
    let quiet_for = |changed_at: &Option<Timestamp>, span: Timestamp| match (now, changed_at) {
        (Some(now), Some(at)) => now.saturating_sub(*at) >= span,
        _ => false,
    };
    let mut remaining = peers
        .iter()
        .filter(|(_, at)| !quiet_for(at, GONE))
        .peekable();
    let mut someone = VersionVector::new();
    if remaining.peek().is_none() && !peers.is_empty() {
        someone.clone_from(own);
    }
    for (vv, _) in remaining {
        someone.merge(vv);
    }
    peers
        .iter()
        .filter(|(_, changed_at)| !quiet_for(changed_at, QUIET))
        .fold(own.intersection(&someone), |point, (vv, _)| {
            point.intersection(vv)
        })
}

/// The frontiers `loro`'s own file is trimmed at: [`trim_point`] against
/// `peers`, or with no peers given, the latest of `floors` and the
/// document's own trim. Never earlier than those: Loro holds no history
/// before the document's own trim, and history a file dropped stays
/// dropped.
fn trim_root(
    loro: &LoroDoc,
    peers: Option<&[(VersionVector, Option<Timestamp>)]>,
    floors: [Option<&Frontiers>; 2],
    now: Option<Timestamp>,
) -> Frontiers {
    let mut root = match peers {
        Some(peers) => trim_point(&loro.oplog_vv(), peers, now),
        None => VersionVector::new(),
    };
    let own = loro.shallow_since_frontiers();
    for floor in floors.into_iter().flatten().chain([&own]) {
        if let Some(vv) = loro.frontiers_to_vv(floor) {
            root.merge(&vv);
        }
    }
    loro.vv_to_frontiers(&root)
}

#[cfg(test)]
thread_local! {
    static NO_MEMOS: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
}

/// Runs `run` with every exact memo of the passes on this thread off, as a
/// test's control: a memo may save work, and never change an outcome.
#[cfg(test)]
pub(crate) fn without_memos<T>(run: impl FnOnce() -> T) -> T {
    NO_MEMOS.with(|off| off.set(true));
    let out = run();
    NO_MEMOS.with(|off| off.set(false));
    out
}

/// Whether the passes on this thread use their exact memos: always, but
/// under [`without_memos`].
pub(crate) fn memos_on() -> bool {
    #[cfg(test)]
    return !NO_MEMOS.with(std::cell::Cell::get);
    #[cfg(not(test))]
    true
}

/// Whether a memo keyed on `doc`'s version may be used or kept: memos are
/// on, and `doc` holds no operation yet to be committed, which would be in
/// its state and in no frontier.
fn memo_usable(doc: &LoroDoc) -> bool {
    memos_on() && doc.get_pending_txn_len() == 0
}

/// [`loro_doc::to_document`] of the Loro document's state, taken from
/// [`LoroState::decoded`] when the state is at the version it was decoded
/// at.
fn decoded(state: &mut LoroState) -> Result<Document, Error> {
    let at = state.doc.state_frontiers();
    let usable = memo_usable(&state.doc);
    if usable
        && let Some((then, doc)) = &state.decoded
        && *then == at
    {
        return Ok(doc.clone());
    }
    let doc = loro_doc::to_document(&state.doc)?;
    if usable {
        state.decoded = Some((at, doc.clone()));
    }
    Ok(doc)
}

/// The base the host's edits in `doc` are found against: the remembered one
/// when `doc` was handed back at its version, or else Loro's state at
/// `doc`'s version, repaired as a pass repairs what it hands back. `None`
/// for a document with no version, or one Loro does not hold.
fn base_for(state: &LoroState, doc: &Document) -> Option<Document> {
    let version = doc.loro_version.as_ref()?;
    if let Some((at, base)) = &state.base
        && at == version
    {
        return Some(base.clone());
    }
    let frontiers = frontiers_of(version)?;
    // `fork_at` refuses a document loaded from a trimmed file.
    let then = state.doc.fork();
    then.checkout(&frontiers).ok()?;
    let mut base = loro_doc::to_document(&then).ok()?;
    for node in base.nodes.values_mut() {
        node.content.local = false;
    }
    // Loro's state at the version gives the places the hand-back's repair
    // used, so the base repairs as the document it was handed back as.
    let known = places_of(&closed_parents(&then, &base));
    tree::repair_unreachable_ancestry_knowing(&mut base, &known);
    Some(base)
}

/// Each closed group or split that a node of `doc` is filed under, directly
/// or through other closed ones, as Loro last held it: where the repair
/// files the node (spec §5.2). Read from Loro's state alone, so every device
/// that holds the same operations repairs alike, pass after pass and across
/// restarts.
fn closed_parents(loro: &LoroDoc, doc: &Document) -> Document {
    let mut closed = Document::new();
    let mut missing: Vec<NodeId> = doc
        .nodes
        .values()
        .filter_map(|node| node.placement.parent)
        .filter(|parent| !doc.nodes.contains_key(parent))
        .collect();
    while let Some(id) = missing.pop() {
        if closed.nodes.contains_key(&id) {
            continue;
        }
        if let Some(node) = loro_doc::closed_node(loro, id) {
            missing.extend(
                node.placement
                    .parent
                    .filter(|parent| !doc.nodes.contains_key(parent)),
            );
            closed.nodes.insert(id, node);
        }
    }
    closed
}

/// Writes into Loro, as an edit, the place the repair gave each synced node
/// of `unrepaired` it filed out from under a closed node of `placing`.
///
/// The place is where Loro last held the closed group, which every device
/// holding the same operations reads alike, and the repair keeps the node's
/// stamps, so devices that write it at once write the same value. Written,
/// the node no longer needs the group's map, which [`clear_closed`] then
/// empties.
fn write_refiled(
    loro: &LoroDoc,
    unrepaired: &Document,
    repaired: &Document,
    placing: &Document,
) -> Result<(), Error> {
    let mut written = unrepaired.clone();
    let mut moved = false;
    for (id, node) in &mut written.nodes {
        let filed_in_closed = node
            .placement
            .parent
            .is_some_and(|parent| placing.nodes.contains_key(&parent));
        if let Some(now) = repaired.nodes.get(id).filter(|_| filed_in_closed)
            && now.placement != node.placement
        {
            node.placement = now.placement.clone();
            moved = true;
        }
    }
    if moved {
        loro_doc::apply_local(loro, Some(unrepaired), &written)?;
    }
    Ok(())
}

fn places_of(closed: &Document) -> tree::KnownPlaces {
    let mut known = tree::KnownPlaces::default();
    known.note(closed);
    known
}

/// Empties the map Loro keeps of each closed node that holds a value
/// ([`loro_doc::clear_closed`]), and commits. Whether it cleared any.
///
/// A map is cleared only once nothing can still need it. `placing` holds
/// the closed groups a node is filed under, whose kind and placement the
/// repair reads, so each keeps its map while a node is filed there. The
/// close must be at `asked`, the version this pass trims to, which every
/// device not quiet holds, and this document must hold every operation
/// each peer's file was last seen to hold, but a peer [`GONE`] by timer
/// time `now`, as the trim leaves it out. Then each such device's
/// edits made before it held the close are here already, a node filed
/// under the closed group among them, and no device files one there later.
fn clear_closed(
    state: &mut LoroState,
    target: Target,
    asked: &Frontiers,
    placing: &Document,
    now: Option<Timestamp>,
) -> Result<bool, Error> {
    #[cfg(test)]
    if state.keeps_closed_values {
        return Ok(false);
    }
    let own = state.doc.oplog_vv();
    let gone = |peer: &SeenPeer| match (now, peer.changed_at) {
        (Some(now), Some(at)) => now.saturating_sub(at) >= GONE,
        _ => false,
    };
    if !state
        .seen
        .values()
        .all(|peer| gone(peer) || own.includes_vv(&peer.vv))
    {
        return Ok(false);
    }
    let values = match &state.closed_values {
        Some((at, ids)) if *at == own => ids.clone(),
        _ => {
            let ids = loro_doc::closed_holding_values(&state.doc);
            state.closed_values = Some((own.clone(), ids.clone()));
            ids
        }
    };
    let free: Vec<NodeId> = values
        .into_iter()
        .filter(|id| !placing.nodes.contains_key(id))
        .collect();
    if free.is_empty() {
        return Ok(false);
    }
    let [profile, shared] = &mut state.closed_at_trim;
    let memo = match target {
        Target::Profile => profile,
        Target::Shared => shared,
    };
    let known = match memo.take() {
        Some((trim, known)) if trim == *asked => known,
        _ => BTreeMap::new(),
    };
    let (_, known) = memo.insert((asked.clone(), known));
    let unread: Vec<NodeId> = free
        .iter()
        .filter(|id| !known.contains_key(id))
        .copied()
        .collect();
    if !unread.is_empty() {
        let then = state.doc.fork();
        let read = then.checkout(asked).is_ok();
        for id in unread {
            known.insert(id, read && loro_doc::is_closed(&then, id));
        }
    }
    let mut cleared = false;
    for id in free.iter().filter(|id| known.get(id) == Some(&true)) {
        loro_doc::clear_closed(&state.doc, *id)?;
        cleared = true;
    }
    if cleared {
        state.doc.commit();
    }
    Ok(cleared)
}

/// Pairs `doc`, as this pass now holds it, with Loro's current version, and
/// remembers it as the base.
fn settle(state: &mut LoroState, doc: &mut Document) {
    let version = version_of(&state.doc.oplog_frontiers());
    doc.loro_version = Some(version.clone());
    state.base = Some((version, synced_part(doc)));
}

/// `frontiers` as [`Document::loro_version`] spells it: each operation id
/// as `<counter>@<peer>`, in decimal, since a host's JSON reader keeps
/// integers exact only to 2^53.
fn version_of(frontiers: &Frontiers) -> Vec<String> {
    frontiers
        .iter()
        .map(|id| format!("{}@{}", id.counter, id.peer))
        .collect()
}

/// The frontiers [`version_of`] spelled, or `None` for text it did not
/// write.
fn frontiers_of(version: &[String]) -> Option<Frontiers> {
    version
        .iter()
        .map(|id| {
            let (counter, peer) = id.split_once('@')?;
            Some(ID::new(peer.parse().ok()?, counter.parse().ok()?))
        })
        .collect()
}

/// Records a file that could not be used: a newer format in
/// `schema_too_new`, anything else in `errors`.
fn record(report: &mut SyncReport, problem: FileProblem, err: &Error) {
    match err {
        Error::SchemaTooNew { .. } => report.schema_too_new.push(problem),
        _ => report.errors.push(problem),
    }
}

/// Takes every node marked local out of `doc`.
fn take_local(doc: &mut Document) -> BTreeMap<NodeId, Node> {
    let (local, synced) = std::mem::take(&mut doc.nodes)
        .into_iter()
        .partition(|(_, node)| node.content.local);
    doc.nodes = synced;
    local
}

/// `doc` without its local nodes: what Loro holds of it.
fn synced_part(doc: &Document) -> Document {
    let mut synced = doc.clone();
    take_local(&mut synced);
    synced
}
