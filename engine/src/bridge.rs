// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! Old devices' changes into Loro (Loro sync spec, "The bridge: old
//! devices' changes into Loro").
//!
//! Every pass over the folder of a document in Loro reads each `.json` file
//! there still in the old format: other devices', and this device's own
//! until the stub replaces it. A file's absence
//! rule closes what its device saw and closed, as a moved device's recorded
//! old view does ([`crate::migrate::apply_views`]), and what it holds is
//! written into Loro as old-format values ([`absorb`]). Only old-format
//! stamps and watermarks are compared, so no Loro device's clock takes part.
//!
//! What the bridge writes goes under a peer of its own, recorded in the
//! document as a seed ([`loro_doc::register_seed`]). Another Loro device
//! may add the same tab, or set the same value, before it sees a close or
//! an edit made in Loro, and the seed settling every import runs
//! ([`crate::migrate::settle_seeds`]) then takes the close or the edit back,
//! as it does a migration's seed.

use std::collections::BTreeMap;

use loro::LoroDoc;

use crate::crypto::Key;
use crate::loro_doc;
use crate::loro_file::OldView;
use crate::store::{DeviceId, StorageProvider};
use crate::sync::{FileCopies, SyncReport};
use crate::types::{Document, Error};

/// Writes into `loro` what `old`, an old-format file, holds of each node
/// ([`loro_doc::absorb_node`]), and says how many nodes it wrote to. A node
/// Loro never held is added unless the absence rule of one of `views`
/// closes it ([`crate::migrate::closes`]): a device saw it and closed it
/// before the file's device, which never heard of that close, last wrote.
/// Nothing is closed here. The caller commits.
pub(crate) fn absorb(loro: &LoroDoc, old: &Document, views: &[OldView]) -> Result<usize, Error> {
    let mut written = 0;
    for (id, node) in &old.nodes {
        let closes = |legacy: &loro_doc::Legacy| crate::migrate::closes(views, *id, legacy);
        written += usize::from(loro_doc::absorb_node(loro, *id, node, closes)?);
    }
    Ok(written)
}

/// The bridge's work in one shared pass over `loro`, whose edits go under
/// `peer`: reads every old-format `.json` file in `store`
/// ([`crate::sync::old_peers`]), runs each one's absence rule over every
/// node Loro holds, then absorbs each under the bridge's own peer, `bridge`,
/// and records what that peer wrote as a seed. Says how many files it read.
///
/// A file's watermarks are bounded by the newest write of each device that
/// the files and the views `loro` records show, so a claim past every write
/// closes nothing. This device's clock bounds nothing, so a close an old
/// device made reaches Loro whatever this device's clock reads.
#[expect(clippy::too_many_arguments)]
pub(crate) fn pass<S: StorageProvider>(
    store: &S,
    key: &Key,
    device: DeviceId,
    workspace: &str,
    loro: &LoroDoc,
    (peer, bridge): (u64, u64),
    copies: &mut FileCopies,
    report: &mut SyncReport,
) -> Result<usize, Error> {
    let recorded: Vec<OldView> = loro_doc::views(loro).into_values().collect();
    let mut vouched = BTreeMap::new();
    for (writer, at) in recorded.iter().flat_map(|view| &view.seen) {
        let entry = vouched.entry(*writer).or_insert(*at);
        *entry = (*entry).max(*at);
    }
    let files = crate::sync::old_peers(store, key, device, workspace, &vouched, copies, report)?;
    if files.is_empty() {
        return Ok(0);
    }
    // A device's `.json` file that its move began from is older than the
    // view the move recorded, which holds everything the file showed and
    // reaches every device with the device's `.loro` file. Its watermarks
    // cover what the device wrote after the move, which the file lacks, so
    // it closes nothing.
    let read: Vec<OldView> = files
        .iter()
        .filter(|file| {
            !file
                .written_by
                .is_some_and(|writer| moved_from(store, key, workspace, writer))
        })
        .map(crate::migrate::view_of)
        .collect();
    crate::migrate::apply_views(loro, &read)?;
    loro.commit();
    let mut views = recorded;
    views.extend(read);
    loro.set_peer_id(bridge)?;
    // The document goes back to `peer` whatever the absorb does, or a later
    // edit would count as the bridge's.
    let written = files.iter().try_fold(0, |written, file| {
        absorb(loro, file, &views).map(|more| written + more)
    });
    loro.commit();
    let end = loro.oplog_vv().get(&bridge).copied().unwrap_or(0);
    loro.set_peer_id(peer)?;
    if written? > 0 {
        loro_doc::register_seed(loro, bridge, end)?;
        loro.commit();
    }
    Ok(files.len())
}

/// Whether `writer`'s `.json` file in `store` is the one its move began
/// from: the byte-for-byte copy the move keeps beside it matches it. A
/// file written since the copy was taken speaks for what it holds, whole.
fn moved_from<S: StorageProvider>(store: &S, key: &Key, workspace: &str, writer: DeviceId) -> bool {
    store
        .read(&crate::store::premigration_path(key, workspace, writer))
        .is_ok_and(|backup| {
            store
                .read(&crate::store::device_path(key, workspace, writer))
                .is_ok_and(|bytes| backup == bytes)
        })
}
