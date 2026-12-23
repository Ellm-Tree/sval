// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! The WASM boundary: a narrow JSON-in/JSON-out surface over an opaque
//! handle, with storage inverted so the engine never calls back into JS.
//!
//! Only compiled with the `wasm` feature, so native builds and `cargo test`
//! never carry `wasm-bindgen`, `js-sys` or `console_error_panic_hook`. The
//! surface is JSON-shaped: the fork's chrome is JavaScript on the other side
//! of this call regardless, so mirroring [`crate::types::Document`] in
//! `wasm_bindgen` attributes would be a second type system to keep in sync.
//!
//! # Why storage is a preloaded snapshot
//!
//! A privileged Firefox chrome script has no synchronous filesystem API
//! beyond a read-only, worker-only path (`IOUtils.openFileForSyncReading`),
//! and Firefox's `browser_startup_mainthreadio.js` catches main-thread I/O.
//! The WASM consumers in the Firefox tree (translations, the ML backends,
//! pdf.js) run in a worker with I/O inverted: the host does the I/O and hands
//! the engine plain bytes.
//!
//! So the host lists and reads everything under
//! [`sync_prefix`](crate::wasm::sync_prefix) itself, and calls
//! [`SvalDocument::sync`](crate::wasm::SvalDocument::sync) once with that
//! snapshot. The one file [`sync`] might produce comes back as plain bytes on
//! [`SyncOutcome`](crate::wasm::SyncOutcome) for the host to write,
//! atomically, itself. `host::PreloadedStore` implements `StorageProvider`
//! over files already in memory, like [`crate::store::MemoryStore`], so it
//! is tested the same way, with plain `cargo test`.
//!
//! # What this file holds
//!
//! The `wasm_bindgen`-attributed surface: glue that converts JS values to
//! plain Rust ones, delegates to the pure functions in `failure`, `ops`,
//! `views` and `host`, and converts the result back. Only this file touches
//! a `JsValue`. `binding_tests` drives the bindings natively on their
//! success paths. Anything that builds a `JsValue` aborts the process on a
//! non-wasm target, so each refusal is a pure function in those modules,
//! tested there.
//!
//! # Panics
//!
//! `wasm32` code traps rather than unwinds, and Firefox surfaces the trap to
//! its caller as a catchable `RuntimeError`. What is lost is this module
//! *instance*: its memory is left mid-panic, every later call into it is
//! undefined, and the host's in-memory `Document` is gone. [`init`](crate::wasm::init)
//! installs `console_error_panic_hook` so the console shows the panic's file,
//! line and message; it does not make a panic recoverable. So every method
//! returns `Result` on any input the host controls (a bad id string, an
//! out-of-range timestamp, a byte slice of the wrong length).
//!
//! See `docs/host-contract.md` for what a host must implement against this
//! module.

use crate::crypto::Key;
use crate::direct::{Connection, Event};
use crate::failure::{Failure, Invalid, Reason};
use crate::host::{
    give_trim_inputs, group_code_for_display, own_device_path, run_archive_idle, run_archive_now,
    run_archive_peek, run_drop_gone, run_expire_seen, run_import_archived, run_mark_restored,
    run_note_changes, run_restore, run_sync_to, seal_pairing_core,
};
use crate::ops::{
    apply_json, parse_device_id, parse_favorite_guid, parse_markup_page, parse_timestamp, remove,
};
use crate::sync::{FileCopies, Target};
use crate::types::Document;
use crate::views::{
    archived_json, favorites_json, markup_json, markup_pages_json, settings_json, shards_json,
    visits_json,
};
use js_sys::{Array, Uint8Array};
use wasm_bindgen::JsCast;
use wasm_bindgen::prelude::*;

/// The node id of the page node for the address `page` in the `markup`
/// document (markup spec §1).
#[wasm_bindgen(js_name = markupPageId)]
pub fn markup_page_id(page: &str) -> Result<String, JsValue> {
    let page = parse_markup_page(page).map_err(to_js_err)?;
    Ok(crate::types::markup_page_id(page).to_string())
}

/// The node id of the favorite whose guid is `guid` (favorites-native spec
/// §3).
#[wasm_bindgen(js_name = favoriteId)]
pub fn favorite_id(guid: &str) -> Result<String, JsValue> {
    let guid = parse_favorite_guid(guid).map_err(to_js_err)?;
    Ok(crate::types::favorite_id(guid).to_string())
}

/// The node id of setting `key` (settings-sync spec §2), so a host can match
/// a node a pass reports as changed to the setting it holds.
#[wasm_bindgen(js_name = settingId)]
pub fn setting_id(key: &str) -> String {
    crate::types::setting_id(key).to_string()
}

/// The node id of the visit device `device_id` made to `url` at `visited_at`
/// (history-sync spec §3).
#[wasm_bindgen(js_name = visitId)]
pub fn visit_id(device_id: &[u8], url: &str, visited_at: f64) -> Result<String, JsValue> {
    let device = parse_device_id(device_id).map_err(to_js_err)?;
    let at = parse_timestamp(visited_at).map_err(to_js_err)?;
    Ok(crate::types::visit_id(device, url, at).to_string())
}

/// Installs a panic hook that prints a panic's file, line and message to
/// the host's console. Call once, before any other export. It does not make
/// a panic recoverable (see this module's doc comment).
#[wasm_bindgen]
pub fn init() {
    console_error_panic_hook::set_once();
}

/// What [`crate::ENGINE_VERSION`] reports (`docs/host-contract.md` §11).
/// Needs no prior call, not even [`init`].
#[wasm_bindgen(js_name = engineVersion)]
pub fn engine_version() -> String {
    crate::ENGINE_VERSION.to_owned()
}

/// A Kagi Privacy Pass token request: the issuance POST body and the client
/// state [`kagi_token_finalize`] needs (`crate::privacy_pass`).
#[wasm_bindgen]
pub struct KagiTokenRequest {
    body: String,
    state: String,
}

#[wasm_bindgen]
impl KagiTokenRequest {
    #[wasm_bindgen(getter)]
    pub fn body(&self) -> String {
        self.body.clone()
    }

    #[wasm_bindgen(getter)]
    pub fn state(&self) -> String {
        self.state.clone()
    }
}

/// A request for `count` Kagi Privacy Pass tokens under the challenge in
/// `www_authenticate` ([`crate::privacy_pass::token_request`]).
#[wasm_bindgen(js_name = kagiTokenRequest)]
pub fn kagi_token_request(www_authenticate: &str, count: u16) -> Result<KagiTokenRequest, JsValue> {
    let request = crate::privacy_pass::token_request(www_authenticate, count).map_err(to_js_err)?;
    Ok(KagiTokenRequest {
        body: request.body,
        state: request.state,
    })
}

/// The tokens in Kagi's answer to a [`kagi_token_request`]
/// ([`crate::privacy_pass::finalize`]).
#[wasm_bindgen(js_name = kagiTokenFinalize)]
pub fn kagi_token_finalize(state: &str, response: &str) -> Result<Vec<String>, JsValue> {
    crate::privacy_pass::finalize(state, response).map_err(to_js_err)
}

/// Converts a failure to what a host catches: an `Error` whose `message` is
/// for people, whose `code` property is the [`Failure`] code and, where the
/// failure has one, whose `reason` property is its [`Reason`].
fn to_js_err(err: impl Into<Failure>) -> JsValue {
    let failure = err.into();
    let error = js_sys::Error::new(&failure.message);
    // Setting a property on a fresh, unfrozen `Error` cannot fail.
    let _ = js_sys::Reflect::set(
        &error,
        &JsValue::from_str("code"),
        &JsValue::from_str(failure.code),
    );
    if let Some(reason) = failure.reason {
        let _ = js_sys::Reflect::set(
            &error,
            &JsValue::from_str("reason"),
            &JsValue::from_str(reason.as_str()),
        );
    }
    error.into()
}

/// The directory in the shared folder that holds every file Sval keeps there
/// (`crate::store::TOP_DIR`).
#[wasm_bindgen(js_name = topDirName)]
pub fn top_dir_name() -> String {
    crate::store::TOP_DIR.to_owned()
}

/// Whether a folder named `name`, picked as the shared folder, is Sval's own
/// directory in it, so that the folder holding it is the shared folder
/// (`crate::store::is_top_dir_name`). A host splits its own paths, since only
/// it knows its platform's separators.
#[wasm_bindgen(js_name = isTopDirName)]
pub fn is_top_dir_name(name: &str) -> bool {
    crate::store::is_top_dir_name(name)
}

/// The one directory, without a trailing `/`, whose files a host must read
/// before calling [`SvalDocument::sync`]: the files directly in it, never a
/// sibling whose name starts the same (`docs/host-contract.md`).
#[wasm_bindgen(js_name = syncPrefix)]
pub fn sync_prefix(key_bytes: &[u8], workspace: &str) -> Result<String, JsValue> {
    let key = Key::from_bytes(key_bytes).map_err(to_js_err)?;
    Ok(crate::store::workspace_dir(&key, workspace))
}

/// Whether `path` is a device's file in [`sync_prefix`]'s directory, the
/// only files `sync` opens or keeps beside the rest (`store::is_document_file`):
/// a device's `.json`, `.loro` and `.premigration`. A host asks before
/// reporting a file it could not read, so a cloud client's leftovers are no
/// more an error to it than they are to the engine.
#[wasm_bindgen(js_name = isDeviceFile)]
pub fn is_device_file(key_bytes: &[u8], workspace: &str, path: &str) -> Result<bool, JsValue> {
    let key = Key::from_bytes(key_bytes).map_err(to_js_err)?;
    Ok(crate::store::is_document_file(
        &crate::store::workspace_dir(&key, workspace),
        path,
    ))
}

/// Whether `bytes`, read at a device's `.json` path, are the stub a device
/// on Loro leaves there (`crate::crypto::stub`): a file that holds none of
/// the device's document.
#[wasm_bindgen(js_name = isStub)]
pub fn is_stub(bytes: &[u8]) -> bool {
    crate::crypto::is_loro_format(bytes)
}

/// Whether `bytes`, read from `path` in `dir`, a directory of the shared
/// folder's `sval/ws/`, is sealed with `key_bytes`'s key
/// (`crate::store::sealed_with`): undefined when the file says nothing about
/// the key.
#[wasm_bindgen(js_name = sealedWith)]
pub fn sealed_with(
    key_bytes: &[u8],
    dir: &str,
    path: &str,
    bytes: &[u8],
) -> Result<Option<bool>, JsValue> {
    let key = Key::from_bytes(key_bytes).map_err(to_js_err)?;
    Ok(crate::store::sealed_with(&key, dir, path, bytes))
}

/// What `bytes`, a file sealed with `key_bytes`'s key and read at `path`,
/// holds, as text a search can see into (`crate::loro_file::readable`).
#[wasm_bindgen(js_name = readableText)]
pub fn readable_text(key_bytes: &[u8], path: &str, bytes: &[u8]) -> Result<String, JsValue> {
    let key = Key::from_bytes(key_bytes).map_err(to_js_err)?;
    crate::loro_file::readable(&key, path, bytes).map_err(to_js_err)
}

/// This device's own path within [`sync_prefix`]'s directory
/// (`crate::host::own_device_path`).
#[wasm_bindgen(js_name = devicePath)]
pub fn device_path(key_bytes: &[u8], workspace: &str, device_id: &[u8]) -> Result<String, JsValue> {
    own_device_path(key_bytes, workspace, device_id).map_err(to_js_err)
}

/// This device's `.loro` file within [`sync_prefix`]'s directory
/// (`crate::host::own_loro_path`), which a document that has moved to Loro
/// keeps in place of its own `.json` file.
#[wasm_bindgen(js_name = loroPath)]
pub fn loro_path(key_bytes: &[u8], workspace: &str, device_id: &[u8]) -> Result<String, JsValue> {
    crate::host::own_loro_path(key_bytes, workspace, device_id).map_err(to_js_err)
}

/// What puts this device's document in `dir`, a document directory under a
/// store's `sval/ws/` that lists `listed`, back as it was before it moved to
/// Loro (`crate::store::restore_plan`), as JSON: `{ restore: [[from, to]],
/// copies: [path], remove: [path] }`. A host writes each `from`'s bytes at
/// its `to`, removes each of `copies`, then each of `remove`.
#[wasm_bindgen(js_name = restorePaths)]
pub fn restore_paths(dir: &str, device_id: &[u8], listed: Vec<String>) -> Result<String, JsValue> {
    let plan = crate::host::own_restore_plan(dir, device_id, &listed).map_err(to_js_err)?;
    Ok(serde_json::json!({
        "restore": plan.restore,
        "copies": plan.copies,
        "remove": plan.remove,
    })
    .to_string())
}

/// What one call to [`SvalDocument::sync`] produced: the report as JSON
/// (field names per `docs/host-contract.md`), and the one path and bytes, if
/// any, the host must write back, atomically, itself.
#[wasm_bindgen]
pub struct SyncOutcome {
    report_json: String,
    write_path: Option<String>,
    write_bytes: Option<Vec<u8>>,
}

#[wasm_bindgen]
impl SyncOutcome {
    #[wasm_bindgen(getter, js_name = reportJson)]
    pub fn report_json(&self) -> String {
        self.report_json.clone()
    }

    #[wasm_bindgen(getter, js_name = writePath)]
    pub fn write_path(&self) -> Option<String> {
        self.write_path.clone()
    }

    #[wasm_bindgen(getter, js_name = writeBytes)]
    pub fn write_bytes(&self) -> Option<Vec<u8>> {
        self.write_bytes.clone()
    }
}

/// The opaque handle the host holds. Every mutator takes the id and
/// timestamp it needs from the caller, because `wasm32-unknown-unknown` has
/// no ambient clock or entropy source (see [`crate::types::Timestamp`]).
#[wasm_bindgen]
pub struct SvalDocument(Document, FileCopies);

#[wasm_bindgen]
impl SvalDocument {
    /// A fresh, empty document.
    #[wasm_bindgen(constructor)]
    pub fn new() -> SvalDocument {
        SvalDocument(Document::new(), crate::host::host_copies())
    }

    /// Parses `json` as a full document.
    #[wasm_bindgen(js_name = loadJson)]
    pub fn load_json(json: &str) -> Result<SvalDocument, JsValue> {
        Document::from_json(json)
            .map(|doc| SvalDocument(doc, crate::host::host_copies()))
            .map_err(to_js_err)
    }

    /// Takes over what `other`'s sync passes remember, leaving `other` with
    /// nothing remembered, so a copy that replaces `other` does not read
    /// `other`'s files again on its first pass. A pass finds the host's
    /// edits against Loro's state at the document's own `loro_version`,
    /// reading it back from Loro's history when what is remembered belongs
    /// to another version, so which document holds this state never changes
    /// what a pass carries into Loro.
    #[wasm_bindgen(js_name = takeSyncStateFrom)]
    pub fn take_sync_state_from(&mut self, other: &mut SvalDocument) {
        self.1 = std::mem::replace(&mut other.1, crate::host::host_copies());
    }

    /// Serialises the current document to compact JSON, for the host to
    /// parse.
    #[wasm_bindgen(js_name = toJson)]
    pub fn to_json(&self) -> Result<String, JsValue> {
        self.0.to_json().map_err(to_js_err)
    }

    /// Applies the change `op_json` spells: one operation, an object named
    /// by `kind` as `crate::ops::Op` lists them, or `{ kind: "batch", ops }`,
    /// several applied all together or not at all. It is stamped with
    /// `device_id` and `now`, and a refusal leaves the document as it was
    /// (`docs/host-contract.md` §3).
    ///
    /// Answers `{ id, changed }` as JSON: `id` is the node an operation
    /// added, or null, and `changed` is present only from an operation that
    /// may leave the document as it was by design.
    pub fn apply(&mut self, op_json: &str, device_id: &[u8], now: f64) -> Result<String, JsValue> {
        let applied = apply_json(&mut self.0, op_json, device_id, now).map_err(to_js_err)?;
        serde_json::to_string(&applied).map_err(to_js_err)
    }

    /// The sweep (idle-tab archive spec §4.2), on this document as the tree
    /// and `archive` as the Archive, which must be another document.
    /// `sweep_json` is `{ default, seen: { id: ms }, at, exempt: [id],
    /// groupsAndSplits }`: `seen` is this device's record of when it saw
    /// each node change and `at` timer time, which alone decide
    /// idleness ([`crate::timers`]). `now` stamps what the sweep writes.
    /// Answers `{ tabs, entries }`: the tabs it removed and the entries it
    /// added. Both documents change together or neither does.
    #[wasm_bindgen(js_name = archiveIdle)]
    pub fn archive_idle(
        &mut self,
        archive: &mut SvalDocument,
        sweep_json: &str,
        device_id: &[u8],
        now: f64,
    ) -> Result<String, JsValue> {
        run_archive_idle(&mut self.0, &mut archive.0, sweep_json, device_id, now).map_err(to_js_err)
    }

    /// This device's record for this document ([`crate::timers`]), as JSON,
    /// brought up to it at timer time `at`, or `undefined` when
    /// nothing changed. `record_json` is `"{}"` for a record not yet kept.
    /// `active_json`, when given, is `{ id: ms }`, the host's `lastActive`:
    /// a node whose value changed counts as changed.
    #[wasm_bindgen(js_name = noteChanges)]
    pub fn note_changes(
        &self,
        record_json: &str,
        at: f64,
        active_json: Option<String>,
    ) -> Result<Option<String>, JsValue> {
        run_note_changes(&self.0, record_json, at, active_json.as_deref()).map_err(to_js_err)
    }

    /// This device's record for this document ([`crate::timers`]), as JSON,
    /// without the nodes it no longer holds, or `undefined` when the record
    /// held none of them. It reads no time, so it runs before the host has
    /// timer time too.
    #[wasm_bindgen(js_name = dropGone)]
    pub fn drop_gone(&self, record_json: &str) -> Result<Option<String>, JsValue> {
        run_drop_gone(&self.0, record_json).map_err(to_js_err)
    }

    /// Drops every entry of this Archive document this device first saw at
    /// least `retention` before timer time `at`, by its record
    /// for it, as a local edit. Answers the removed ids as a JSON array.
    #[wasm_bindgen(js_name = expireSeen)]
    pub fn expire_seen(
        &mut self,
        record_json: &str,
        retention: f64,
        at: f64,
    ) -> Result<String, JsValue> {
        run_expire_seen(&mut self.0, record_json, retention, at).map_err(to_js_err)
    }

    /// Archives each tab of `ids` of this document into `archive` now, a
    /// pane with its whole split (archive controls spec §6). Answers `{ tabs,
    /// entries }`, as `archiveIdle` does. Both documents change together or
    /// neither does.
    #[wasm_bindgen(js_name = archiveNow)]
    pub fn archive_now(
        &mut self,
        archive: &mut SvalDocument,
        ids: Vec<String>,
        device_id: &[u8],
        now: f64,
    ) -> Result<String, JsValue> {
        run_archive_now(&mut self.0, &mut archive.0, &ids, device_id, now).map_err(to_js_err)
    }

    /// Restores Archive entry `entry` from `archive` into this document, as
    /// a new tab or, with the rest of its split, a new split (idle-tab
    /// archive spec §2). `current` is the workspace it goes to when its own
    /// is gone. `ids` are the new nodes' ids: the split's first when there is
    /// one, then the tabs in pane order; an entry's `restoreIds` says how
    /// many. Answers `{ tabs, split, workspace }`. Both documents change
    /// together or neither does.
    pub fn restore(
        &mut self,
        archive: &mut SvalDocument,
        entry: &str,
        current: &str,
        ids: Vec<String>,
        device_id: &[u8],
        now: f64,
    ) -> Result<String, JsValue> {
        run_restore(
            &mut self.0,
            &mut archive.0,
            entry,
            current,
            &ids,
            device_id,
            now,
        )
        .map_err(to_js_err)
    }

    /// Adds an entry to this Archive document for each tab another browser
    /// archived (idle-tab archive spec §7.6). `entries_json` is `[{ tab,
    /// title, url, workspace, workspaceName, closedAt }]`, `tab` an id the
    /// host mints. Answers the entries' ids. A tab whose entry is already
    /// here, or that the list names twice, throws `id_in_use` and adds
    /// nothing.
    #[wasm_bindgen(js_name = importArchived)]
    pub fn import_archived(
        &mut self,
        entries_json: &str,
        device_id: &[u8],
        now: f64,
    ) -> Result<String, JsValue> {
        run_import_archived(&mut self.0, entries_json, device_id, now).map_err(to_js_err)
    }

    /// Adds an entry to this Archive document for a Peek's page (archive
    /// controls spec §4). `peek_json` is `{ tab, title, url, icon, jar,
    /// local }`, `tab` an id the host mints. Answers the entry's id. A tab
    /// whose entry is already here throws `id_in_use` and adds nothing.
    #[wasm_bindgen(js_name = archivePeek)]
    pub fn archive_peek(
        &mut self,
        peek_json: &str,
        device_id: &[u8],
        now: f64,
    ) -> Result<String, JsValue> {
        run_archive_peek(&mut self.0, peek_json, device_id, now).map_err(to_js_err)
    }

    /// Marks entry `entry` of this Archive document restored, and changes
    /// nothing else: the host opened a Peek's entry itself.
    #[wasm_bindgen(js_name = markRestored)]
    pub fn mark_restored(
        &mut self,
        entry: &str,
        device_id: &[u8],
        now: f64,
    ) -> Result<(), JsValue> {
        run_mark_restored(&mut self.0, entry, device_id, now).map_err(to_js_err)
    }

    /// Every entry in this Archive document as a JSON array, newest first:
    /// `[{ id, url, title, icon, workspace, workspaceName, closedAt, device,
    /// restored, split, pane, group, peek, restoreIds, local }]`. `closedAt`
    /// is no later than `now`.
    pub fn archived(&self, now: f64) -> Result<String, JsValue> {
        let now = parse_timestamp(now).map_err(to_js_err)?;
        archived_json(&self.0, now).map_err(to_js_err)
    }

    /// Every setting as a JSON object, `{ key: value | null }`.
    pub fn settings(&self) -> Result<String, JsValue> {
        settings_json(&self.0).map_err(to_js_err)
    }

    /// Every favorite, folder and separator as a JSON array of `{ id, kind,
    /// guid, parent, order, name, url, pinned, pinScope,
    /// contentAt, placementAt, added }`, ordered by parent and then by order
    /// among siblings.
    pub fn favorites(&self) -> Result<String, JsValue> {
        favorites_json(&self.0).map_err(to_js_err)
    }

    /// Every note on the page `page`, replies included, as a JSON array of
    /// `{ id, replyTo, order, annotation, offset, contentAt, placementAt }`,
    /// ordered by `replyTo` and then by order among siblings.
    pub fn markup(&self, page: &str) -> Result<String, JsValue> {
        markup_json(&self.0, page).map_err(to_js_err)
    }

    /// Every page with notes, as a JSON array of `{ page, notes }`, `notes`
    /// counting a page's own notes, ordered by address.
    #[wasm_bindgen(js_name = markupPages)]
    pub fn markup_pages(&self) -> Result<String, JsValue> {
        markup_pages_json(&self.0).map_err(to_js_err)
    }

    /// Every visit as a JSON array of `{ id, url, title, visitedAt,
    /// transition, device, workspace }`, oldest first. `device` is the hex id
    /// of the device that made the visit, and `workspace` the id of the
    /// workspace it was made in, or null.
    pub fn visits(&self) -> Result<String, JsValue> {
        visits_json(&self.0).map_err(to_js_err)
    }

    /// Every shard the history index lists as a JSON array of `{ name,
    /// changedAt, changedBy }`, newest week first. `changedBy` is the hex id
    /// of the device that wrote at `changedAt`.
    pub fn shards(&self) -> Result<String, JsValue> {
        shards_json(&self.0).map_err(to_js_err)
    }

    /// Deletes `id` and everything beneath it ([`Document::remove`]). This is
    /// closing a tab, and deleting a group, a workspace or a Favorites folder
    /// with its contents: the records go, with no tombstone (spec §5.4), so
    /// there is nothing to stamp. The engine keeps no history of closed
    /// tabs; Firefox's own recently-closed list does, locally.
    pub fn remove(&mut self, id: &str) -> Result<(), JsValue> {
        remove(&mut self.0, id).map_err(to_js_err)
    }

    /// Runs one sync pass against a snapshot the host already fetched:
    /// `paths[i]` names `files[i]`'s bytes, and must include every file
    /// under [`sync_prefix`]'s result, **this device's own file included if
    /// it exists**. Omitting it can lose what this device wrote offline (see
    /// [`crate::sync::sync_remembering`] on reading its own file first).
    ///
    /// `shared` is true for a snapshot of the folder devices exchange files
    /// through, and false or absent for this device's copy in its profile
    /// ([`crate::sync::Target`]).
    ///
    /// `clamp_from`, the time this device's first time reading arrived,
    /// pulls back the stamps it took before then, as
    /// [`crate::sync::sync_remembering`] describes, which says on which
    /// passes to pass it.
    ///
    /// `timer_now` is timer time, absent while the host has
    /// none, and `shared_folder` whether the host syncs this document
    /// through a shared folder, absent while it cannot tell. Pass both on
    /// every pass: a document that has moved to Loro trims its files by
    /// them ([`crate::sync::FileCopies::set_timer_now`]).
    #[expect(clippy::too_many_arguments)]
    pub fn sync(
        &mut self,
        key_bytes: &[u8],
        device_id: &[u8],
        workspace: &str,
        paths: Vec<String>,
        files: Array,
        now: f64,
        shared: Option<bool>,
        clamp_from: Option<f64>,
        timer_now: Option<f64>,
        shared_folder: Option<bool>,
    ) -> Result<SyncOutcome, JsValue> {
        if paths.len() != files.length() as usize {
            return Err(to_js_err(Invalid::new(
                Reason::PathsFilesMismatch,
                format!(
                    "paths and files must be the same length: {} paths, {} files",
                    paths.len(),
                    files.length()
                ),
            )));
        }
        let mut peer_files = Vec::with_capacity(paths.len());
        for (index, path) in paths.into_iter().enumerate() {
            let item = files.get(index as u32);
            let bytes: Uint8Array = item.dyn_into().map_err(|value| {
                to_js_err(Invalid::new(
                    Reason::FileNotBytes,
                    format!("file at index {index} is not a Uint8Array: {value:?}"),
                ))
            })?;
            peer_files.push((path, bytes.to_vec()));
        }
        let target = if shared == Some(true) {
            Target::Shared
        } else {
            Target::Profile
        };
        give_trim_inputs(&mut self.1, timer_now, shared_folder).map_err(to_js_err)?;
        let (report, write) = run_sync_to(
            &mut self.0,
            &mut self.1,
            key_bytes,
            device_id,
            workspace,
            peer_files,
            now,
            target,
            clamp_from,
        )
        .map_err(to_js_err)?;
        let report_json = serde_json::to_string(&report).map_err(to_js_err)?;
        Ok(SyncOutcome {
            report_json,
            write_path: write.as_ref().map(|(path, _)| path.clone()),
            write_bytes: write.map(|(_, bytes)| bytes),
        })
    }

    /// Puts this document's tree back as `earlier` holds it, stamped with
    /// `device_id` and `now` ([`Document::revert_to`]): restoring a backup.
    #[wasm_bindgen(js_name = revertTo)]
    pub fn revert_to(
        &mut self,
        earlier: &SvalDocument,
        device_id: &[u8],
        now: f64,
    ) -> Result<(), JsValue> {
        let device = parse_device_id(device_id).map_err(to_js_err)?;
        let now = parse_timestamp(now).map_err(to_js_err)?;
        self.0.revert_to(&earlier.0, device, now);
        Ok(())
    }

    /// Plaintext JSON export, independent of the encrypted sync path: the
    /// escape hatch spec §6.7 promises.
    #[wasm_bindgen(js_name = exportJson)]
    pub fn export_json(&self) -> Result<String, JsValue> {
        crate::sync::export_json(&self.0).map_err(to_js_err)
    }
}

impl Default for SvalDocument {
    fn default() -> Self {
        Self::new()
    }
}

/// What a computer announces beside `nonce`, 16 random bytes, on a local
/// network ([`Key::announcement`]).
#[wasm_bindgen(js_name = directAnnouncement)]
pub fn direct_announcement(key_bytes: &[u8], nonce: &[u8]) -> Result<Vec<u8>, JsValue> {
    let key = Key::from_bytes(key_bytes).map_err(to_js_err)?;
    let nonce: &[u8; 16] = nonce.try_into().map_err(|_| {
        let message = format!("a nonce is 16 bytes, got {}", nonce.len());
        to_js_err(Invalid::new(Reason::BadNonce, message))
    })?;
    Ok(key.announcement(nonce).to_vec())
}

/// One connection to another of the user's devices ([`Connection`]), which
/// syncs one document. `now` is a count of milliseconds that only goes
/// forward.
#[wasm_bindgen]
pub struct DirectConnection {
    connection: Connection,
    key: Key,
    document: String,
}

#[wasm_bindgen]
impl DirectConnection {
    /// The end of a connection this device opened, when `starts`, or
    /// accepted, syncing the document named `document`.
    #[wasm_bindgen(constructor)]
    pub fn new(
        key_bytes: &[u8],
        device_id: &[u8],
        document: String,
        starts: bool,
        now: f64,
    ) -> Result<DirectConnection, JsValue> {
        let key = Key::from_bytes(key_bytes).map_err(to_js_err)?;
        let device = parse_device_id(device_id).map_err(to_js_err)?;
        let connection = Connection::new(&key, device, starts, elapsed(now)).map_err(to_js_err)?;
        Ok(DirectConnection {
            connection,
            key,
            document,
        })
    }

    /// Takes in bytes from the other end, and answers whether changes wait
    /// for `document`'s next profile pass. It throws when the connection is
    /// over.
    pub fn receive(
        &mut self,
        bytes: &[u8],
        document: &mut SvalDocument,
        now: f64,
    ) -> Result<bool, JsValue> {
        let mut held = [(self.document.as_str(), &mut document.1)];
        let events = self
            .connection
            .receive(&self.key, bytes, &mut held, elapsed(now))
            .map_err(to_js_err)?;
        Ok(events
            .iter()
            .any(|event| matches!(event, Event::Changed(_))))
    }

    /// Queues what the other end lacks, and ends a connection whose other
    /// end is late or gone. Call it after [`DirectConnection::receive`],
    /// after each profile pass and every few seconds. It throws when the
    /// connection is over.
    pub fn advance(&mut self, document: &mut SvalDocument, now: f64) -> Result<(), JsValue> {
        self.connection.tick(elapsed(now)).map_err(to_js_err)?;
        let held = [(self.document.as_str(), &mut document.1)];
        self.connection.advance(&self.key, &held).map_err(to_js_err)
    }

    /// Sends where a tab is being read (`docs/host-contract.md` §13), and
    /// answers whether it waits for the next `advance`.
    pub fn place(&mut self, place: &str, now: f64) -> Result<bool, JsValue> {
        let place = serde_json::from_str(place)
            .map_err(|err| to_js_err(Failure::coded("invalid_place", err.to_string())))?;
        self.connection
            .place(place, elapsed(now))
            .map_err(to_js_err)
    }

    /// The places the other end sent since this was last called, as a JSON
    /// array.
    #[wasm_bindgen(js_name = takePlaces)]
    pub fn take_places(&mut self) -> Result<String, JsValue> {
        serde_json::to_string(&self.connection.take_places())
            .map_err(|err| to_js_err(Failure::coded("internal_error", err.to_string())))
    }

    /// The bytes to send, which this hands over.
    #[wasm_bindgen(js_name = takeOutput)]
    pub fn take_output(&mut self) -> Vec<u8> {
        self.connection.take_output()
    }

    /// The device at the other end as lowercase hex, once it has proved that
    /// it holds the key.
    #[wasm_bindgen(getter)]
    pub fn other(&self) -> Option<String> {
        self.connection.other().map(|device| device.to_string())
    }

    /// Whether two devices that each opened a connection to the other keep
    /// this one.
    #[wasm_bindgen(getter, js_name = isKept)]
    pub fn is_kept(&self) -> bool {
        self.connection.is_kept()
    }
}

/// A host's monotonic milliseconds as the connection counts them.
fn elapsed(now: f64) -> u64 {
    // A float past either end of the range becomes that end, and NaN 0.
    now as u64
}

/// A fresh pairing code, grouped for display (`"K7Q4-8MTZ-3RJW"`). A host UI
/// shows it exactly as returned, and `normalize_code` accepts it back as
/// typed.
///
/// Fallible: entropy comes from the host's `crypto.getRandomValues`
/// (`docs/host-contract.md` §2), which can fail, and a panic would take down
/// this module instance.
#[wasm_bindgen(js_name = generatePairingCode)]
pub fn generate_pairing_code() -> Result<String, JsValue> {
    let code = crate::pairing::generate_code().map_err(to_js_err)?;
    group_code_for_display(&code).ok_or_else(|| {
        to_js_err(Failure::coded(
            "internal_error",
            format!(
                "generate_code produced a code of the wrong shape ({} chars)",
                code.len()
            ),
        ))
    })
}

/// Seals `key_bytes` under `code` until `now + ttl_ms`
/// ([`crate::pairing::seal`]). `code` is used exactly as given: normalize
/// user-entered text (dashes, case, whitespace) with
/// [`crate::pairing::normalize_code`] first.
#[wasm_bindgen(js_name = sealPairing)]
pub fn seal_pairing(
    key_bytes: &[u8],
    code: &str,
    now: f64,
    ttl_ms: f64,
) -> Result<Vec<u8>, JsValue> {
    seal_pairing_core(key_bytes, code, now, ttl_ms).map_err(to_js_err)
}

/// Recovers the 32-byte document key from `bytes`, given the code it was
/// sealed under. A wrong code rejects with code `bad_pairing_code`
/// ([`crate::types::Error::BadPairingCode`]), and a file that is not a
/// well-formed pairing file with `malformed_pairing_file`
/// ([`crate::types::Error::MalformedPairingFile`]).
#[wasm_bindgen(js_name = openPairing)]
pub fn open_pairing(bytes: &[u8], code: &str) -> Result<Vec<u8>, JsValue> {
    let key = crate::pairing::open(bytes, code).map_err(to_js_err)?;
    Ok(key.to_bytes().to_vec())
}

/// Reads a pairing file's expiry without needing the code; see
/// [`crate::pairing::expires_at`].
#[wasm_bindgen(js_name = pairingExpiresAt)]
pub fn pairing_expires_at(bytes: &[u8]) -> Result<f64, JsValue> {
    let expires_at = crate::pairing::expires_at(bytes).map_err(to_js_err)?;
    Ok(expires_at as f64)
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::ops::{apply_batch, parse_id};
    use crate::store::DeviceId as StoreDeviceId;

    #[test]
    fn only_the_stub_is_a_stub() {
        let key = Key::generate();
        let path = "sval/ws/d/0a.json";
        assert!(is_stub(&crate::crypto::stub(&key, path).unwrap()));
        let (_, sealed) = crate::store::seal_document(&key, path, &Document::new()).unwrap();
        assert!(!is_stub(&sealed));
    }

    #[test]
    fn a_write_with_an_address_carries_its_local_mark_and_one_without_cannot() {
        let device = [1; 16];
        let ws = "00000000-0000-0000-0000-000000000001";
        let tab = "00000000-0000-0000-0000-000000000002";
        let mut doc = Document::new();
        let ops = serde_json::json!([
            { "kind": "addWorkspace", "name": "W", "id": ws },
            { "kind": "addTab", "parent": ws, "name": "Notes",
              "url": "file:///notes.html", "id": tab, "local": true },
            { "kind": "addFavorite", "favoriteKind": "folder",
              "guid": "toolbar_____", "name": "" },
            { "kind": "addFavorite", "favoriteKind": "favorite",
              "guid": "notesfavor01", "parent": favorite_id("toolbar_____").unwrap(),
              "name": "Notes", "url": "file:///notes.html", "local": true },
        ]);
        apply_batch(&mut doc, &ops.to_string(), &device, 10.0).unwrap();
        let tab_id = parse_id(tab).unwrap();
        assert!(doc.node(tab_id).unwrap().content.local);
        let rows: serde_json::Value = serde_json::from_str(&favorites_json(&doc).unwrap()).unwrap();
        assert_eq!(rows[0]["local"], false);
        assert_eq!(rows[1]["local"], true);

        doc.rename(tab_id, "Renamed", StoreDeviceId::from_bytes(device), 20);
        assert!(doc.node(tab_id).unwrap().content.local, "a rename keeps it");
        let synced = serde_json::json!([
            { "kind": "setContent", "id": tab, "name": "Web", "url": "https://w.example/" },
        ]);
        apply_batch(&mut doc, &synced.to_string(), &device, 30.0).unwrap();
        assert!(!doc.node(tab_id).unwrap().content.local);

        let bare = serde_json::json!([
            { "kind": "setContent", "id": ws, "name": "W", "local": true },
        ]);
        let err = apply_batch(&mut doc, &bare.to_string(), &device, 40.0).unwrap_err();
        assert!(
            err.message.contains("only a node with an address"),
            "{err:?}"
        );
        assert!(!doc.node(parse_id(ws).unwrap()).unwrap().content.local);
    }
}

/// The bindings a host calls, driven natively on their success paths. A
/// refusal builds a `JsValue`, which only a wasm host can do, so each
/// refusal is tested on the pure check it calls instead.
#[cfg(test)]
mod binding_tests {
    use super::*;
    use crate::ops::parse_id;
    use crate::store::DeviceId;
    use crate::types::NodeKind;
    use serde_json::json;
    use std::collections::BTreeMap;

    const DEVICE: [u8; 16] = [0xa; 16];

    fn id(n: u128) -> String {
        uuid::Uuid::from_u128(n).to_string()
    }

    /// Applies `op` through the binding and answers what it reports.
    fn apply(doc: &mut SvalDocument, op: serde_json::Value, now: f64) -> serde_json::Value {
        serde_json::from_str(&doc.apply(&op.to_string(), &DEVICE, now).unwrap()).unwrap()
    }

    #[test]
    fn a_copy_takes_the_sync_state_and_leaves_none_behind() {
        let mut held = one_workspace();
        held.1 = FileCopies::with_peer(5);
        let mut copy = SvalDocument::load_json(&held.to_json().unwrap()).unwrap();
        assert_eq!(copy.1.peer, None);
        copy.take_sync_state_from(&mut held);
        assert_eq!(copy.1.peer, Some(5));
        assert_eq!(held.1.peer, None);
    }

    #[test]
    fn the_browser_is_told_the_loro_file_beside_the_json_file() {
        let key = [7u8; 32];
        let path = loro_path(&key, "workspaces", &DEVICE).unwrap();
        let store_key = Key::from_bytes(&key).unwrap();
        let device = crate::store::DeviceId::from_bytes(DEVICE);
        assert_eq!(
            path,
            crate::store::loro_path(&store_key, "workspaces", device)
        );
    }

    #[test]
    fn the_browser_is_told_what_restoring_from_before_the_update_writes_and_removes() {
        let key = [7u8; 32];
        let store_key = Key::from_bytes(&key).unwrap();
        let device = crate::store::DeviceId::from_bytes(DEVICE);
        let dir = crate::store::workspace_dir(&store_key, "workspaces");
        let loro = crate::store::loro_path(&store_key, "workspaces", device);
        let json = crate::store::device_path(&store_key, "workspaces", device);
        let backup = crate::store::premigration_path(&store_key, "workspaces", device);
        let listed = vec![loro.clone(), format!("{loro}.bak"), backup.clone()];
        let plan: serde_json::Value =
            serde_json::from_str(&restore_paths(&dir, &DEVICE, listed).unwrap()).unwrap();
        assert_eq!(
            plan,
            serde_json::json!({
                "restore": [[backup, json]],
                "copies": [format!("{loro}.bak")],
                "remove": [loro],
            })
        );
    }

    #[test]
    fn every_document_the_browser_holds_moves_to_loro() {
        let mut held = one_workspace();
        assert!(held.1.moves_to_loro);
        let mut copy = SvalDocument::load_json(&held.to_json().unwrap()).unwrap();
        assert!(copy.1.moves_to_loro);
        copy.take_sync_state_from(&mut held);
        assert!(copy.1.moves_to_loro);
        assert!(held.1.moves_to_loro, "what is left behind moves too");
    }

    /// A document holding workspace 1.
    fn one_workspace() -> SvalDocument {
        let mut doc = SvalDocument::new();
        apply(
            &mut doc,
            json!({ "kind": "addWorkspace", "name": "W", "id": id(1) }),
            1.0,
        );
        doc
    }

    fn add_tab(doc: &mut SvalDocument, n: u128, now: f64) {
        let op = json!({
            "kind": "addTab", "parent": id(1), "name": "T", "url": "https://t.example/", "id": id(n),
        });
        apply(doc, op, now);
    }

    fn node(doc: &SvalDocument, n: u128) -> Option<&crate::types::Node> {
        doc.0.node(uuid::Uuid::from_u128(n))
    }

    #[test]
    fn set_local_marks_a_tab_through_the_binding() {
        let mut doc = one_workspace();
        add_tab(&mut doc, 2, 2.0);
        apply(
            &mut doc,
            json!({ "kind": "setLocal", "id": id(2), "local": true }),
            3.0,
        );
        assert!(node(&doc, 2).unwrap().content.local);
        apply(
            &mut doc,
            json!({ "kind": "setLocal", "id": id(2), "local": false }),
            4.0,
        );
        assert!(!node(&doc, 2).unwrap().content.local);
    }

    #[test]
    fn revert_to_puts_the_tree_back_through_the_binding() {
        let mut doc = one_workspace();
        add_tab(&mut doc, 2, 2.0);
        let earlier = SvalDocument::load_json(&doc.to_json().unwrap()).unwrap();

        doc.remove(&id(2)).unwrap();
        add_tab(&mut doc, 3, 3.0);
        doc.revert_to(&earlier, &DEVICE, 9.0).unwrap();

        assert!(node(&doc, 3).is_none(), "the tab made since is gone");
        let back = node(&doc, 2).expect("the tab removed since is back");
        assert_eq!(back.content_at, 9, "stamped at the restore");
        assert_eq!(back.content_by, Some(DeviceId::from_bytes(DEVICE)));
    }

    #[test]
    fn move_workspace_puts_a_workspace_in_its_new_place() {
        let mut doc = one_workspace();
        apply(
            &mut doc,
            json!({ "kind": "addWorkspace", "name": "W", "id": id(2) }),
            1.0,
        );
        apply(
            &mut doc,
            json!({ "kind": "moveWorkspace", "id": id(2), "after": id(1) }),
            2.0,
        );
        let order = |n| node(&doc, n).unwrap().placement.order.clone();
        assert!(order(2) < order(1), "the second now sorts first");
        assert_eq!(node(&doc, 2).unwrap().placement_at, 2);
    }

    #[test]
    fn a_split_round_trips_through_to_json_and_load_json_with_its_name_and_shares() {
        let mut doc = one_workspace();
        for n in [2, 3] {
            add_tab(&mut doc, n, 2.0);
        }
        let split = json!({
            "kind": "addSplit", "parent": id(1), "name": "Docs", "id": id(4),
            "before": id(2), "after": id(3),
        });
        apply(&mut doc, split, 3.0);
        apply(
            &mut doc,
            json!({ "kind": "moveNode", "id": id(2), "newParent": id(4) }),
            4.0,
        );
        let second =
            json!({ "kind": "moveNode", "id": id(3), "newParent": id(4), "before": id(2) });
        apply(&mut doc, second, 4.0);
        let shares =
            json!({ "kind": "setContent", "id": id(4), "name": "Docs", "shares": [40.0, 60.0] });
        apply(&mut doc, shares, 5.0);

        let json = doc.to_json().unwrap();
        let back = SvalDocument::load_json(&json).unwrap();
        assert_eq!(back.to_json().unwrap(), json);
        let split = node(&back, 4).unwrap();
        assert_eq!(split.kind, crate::types::NodeKind::Split);
        assert_eq!(split.content.name, "Docs");
        assert_eq!(split.content.shares, Some(vec![40.0, 60.0]));
        let raw: serde_json::Value = serde_json::from_str(&json).unwrap();
        let on_disk = &raw["nodes"][id(4)];
        assert_eq!(on_disk["kind"], "split");
        assert_eq!(
            on_disk["content"]["shares"],
            serde_json::json!([40.0, 60.0])
        );
        assert_eq!(
            crate::tree::children(&back.0, uuid::Uuid::from_u128(4)),
            vec![uuid::Uuid::from_u128(2), uuid::Uuid::from_u128(3)]
        );
    }

    #[test]
    fn a_tab_added_between_two_siblings_is_drawn_between_them() {
        let mut doc = one_workspace();
        for n in [2, 3] {
            add_tab(&mut doc, n, 2.0);
        }
        let between = json!({
            "kind": "addTab", "parent": id(1), "name": "T", "url": "https://t.example/",
            "id": id(4), "before": id(2), "after": id(3),
        });
        apply(&mut doc, between, 3.0);
        let children: Vec<_> = crate::tree::children(&doc.0, uuid::Uuid::from_u128(1))
            .into_iter()
            .map(|n| n.as_u128())
            .collect();
        assert_eq!(children, vec![2, 4, 3]);
        let added = node(&doc, 4).unwrap();
        assert_eq!(added.placement_at, 3, "one placement fact, from the add");
    }

    #[test]
    fn parse_id_reads_a_uuid_and_refuses_anything_else() {
        assert_eq!(parse_id(&id(7)), Ok(uuid::Uuid::from_u128(7)));
        assert_eq!(
            parse_id("not-a-uuid").unwrap_err().reason,
            Reason::BadNodeId
        );
    }

    #[test]
    fn the_free_functions_answer_with_the_engines_own_values() {
        let key = crate::types::test_support::test_key();
        let key_bytes = key.to_bytes();
        assert_eq!(engine_version(), crate::ENGINE_VERSION);
        assert_eq!(
            favorite_id("toolbar_____").unwrap(),
            crate::types::favorite_id("toolbar_____").to_string()
        );
        assert_eq!(
            setting_id("browser.startup.homepage"),
            crate::types::setting_id("browser.startup.homepage").to_string()
        );
        assert_eq!(
            visit_id(&DEVICE, "https://e.example/", 1_000.0).unwrap(),
            crate::types::visit_id(DeviceId::from_bytes(DEVICE), "https://e.example/", 1_000)
                .to_string()
        );
        assert_eq!(
            sync_prefix(&key_bytes, "ws-1").unwrap(),
            crate::store::workspace_dir(&key, "ws-1")
        );
        assert_eq!(
            device_path(&key_bytes, "ws-1", &DEVICE).unwrap(),
            crate::store::device_path(&key, "ws-1", DeviceId::from_bytes(DEVICE))
        );
        let own = device_path(&key_bytes, "ws-1", &DEVICE).unwrap();
        assert!(is_device_file(&key_bytes, "ws-1", &own).unwrap());
        assert!(is_device_file(&key_bytes, "ws-1", &own.replace(".json", " (1).json")).unwrap());
        assert!(!is_device_file(&key_bytes, "ws-1", &own.replace(".json", ".tmp")).unwrap());
        for kept in [".loro", " (1).loro", ".premigration"] {
            assert!(
                is_device_file(&key_bytes, "ws-1", &own.replace(".json", kept)).unwrap(),
                "{kept}"
            );
        }

        let dir = sync_prefix(&key_bytes, "ws-1").unwrap();
        let sealed = crate::crypto::seal(&key, own.as_bytes(), b"{}").unwrap();
        assert_eq!(
            sealed_with(&key_bytes, &dir, &own, &sealed).unwrap(),
            Some(true)
        );
        let other = crate::crypto::Key::generate().to_bytes();
        assert_eq!(
            sealed_with(&other, &dir, &own, &sealed).unwrap(),
            Some(false)
        );
        let stray = format!("{dir}/.DS_Store");
        assert_eq!(
            sealed_with(&key_bytes, &dir, &stray, &sealed).unwrap(),
            None
        );
    }

    #[test]
    fn the_folder_layout_a_host_reads_is_the_engines() {
        assert_eq!(top_dir_name(), crate::store::TOP_DIR);
        assert!(is_top_dir_name("sval"));
        assert!(!is_top_dir_name("Sval"));
    }

    #[test]
    fn a_pairing_round_trips_through_the_bindings() {
        let key = crate::types::test_support::test_key();
        let code = generate_pairing_code().unwrap();
        assert!(crate::pairing::normalize_code(&code).is_some(), "{code}");
        let file =
            seal_pairing(&key.to_bytes(), &code.replace('-', ""), 1_000.0, 60_000.0).unwrap();
        assert_eq!(pairing_expires_at(&file).unwrap(), 61_000.0);
        assert_eq!(
            open_pairing(&file, &code.replace('-', "")).unwrap(),
            key.to_bytes().to_vec()
        );
    }

    #[test]
    fn kagi_tokens_are_issued_through_the_bindings() {
        let issuer = crate::privacy_pass::tests::Issuer::new(
            privacypass::TokenType::BatchedTokenRistretto255,
        );
        let request = kagi_token_request(&issuer.header, 2).unwrap();
        let tokens =
            kagi_token_finalize(&request.state(), &issuer.answer(&request.body())).unwrap();
        assert_eq!(tokens.len(), 2);
    }

    #[test]
    fn a_sync_outcome_hands_the_host_what_it_holds() {
        let outcome = SyncOutcome {
            report_json: "{}".into(),
            write_path: Some("sval/ws/a/1.json".into()),
            write_bytes: Some(vec![1, 2]),
        };
        assert_eq!(outcome.report_json(), "{}");
        assert_eq!(outcome.write_path().as_deref(), Some("sval/ws/a/1.json"));
        assert_eq!(outcome.write_bytes(), Some(vec![1, 2]));
    }

    #[test]
    fn the_archive_methods_change_both_documents_and_answer_what_they_did() {
        const HOUR: f64 = 3_600_000.0;
        let (mut tree, mut archive) = (SvalDocument::new(), SvalDocument::new());
        let ops = json!([
            { "kind": "addWorkspace", "name": "W", "id": id(1) },
            { "kind": "addTab", "parent": id(1), "name": "T", "url": "https://t.example/", "id": id(10) },
            { "kind": "addTab", "parent": id(1), "name": "U", "url": "https://u.example/", "id": id(11) },
        ]);
        let batch = apply(&mut tree, json!({ "kind": "batch", "ops": ops }), 1.0);
        assert_eq!(batch, json!({ "id": null }));
        assert!(node(&tree, 11).is_some());

        let choice = json!({ "kind": "setAutoArchive", "id": id(1), "choice": "12h" });
        apply(&mut tree, choice, 2.0);
        assert_eq!(
            node(&tree, 1).unwrap().lifecycle.auto_archive.as_deref(),
            Some("12h")
        );
        let used = json!({ "kind": "markUsed", "id": id(10) });
        assert_eq!(apply(&mut tree, used.clone(), HOUR)["changed"], true);
        assert_eq!(apply(&mut tree, used, HOUR + 1.0)["changed"], false);

        let now: serde_json::Value = serde_json::from_str(
            &tree
                .archive_now(&mut archive, vec![id(11)], &DEVICE, 2.0 * HOUR)
                .unwrap(),
        )
        .unwrap();
        assert_eq!(now["tabs"], serde_json::json!([id(11)]));
        let record = tree.note_changes("{}", HOUR, None).unwrap().unwrap();
        let seen: serde_json::Value = serde_json::from_str(&record).unwrap();
        assert_eq!(seen[id(10)]["at"], 3_600_000);
        assert!(
            tree.note_changes(&record, 2.0 * HOUR, None)
                .unwrap()
                .is_none()
        );
        let sweep = serde_json::json!({ "default": "7d", "seen": { id(10): HOUR }, "at": 24.0 * HOUR,
            "exempt": [] });
        let idle: serde_json::Value = serde_json::from_str(
            &tree
                .archive_idle(&mut archive, &sweep.to_string(), &DEVICE, 24.0 * HOUR)
                .unwrap(),
        )
        .unwrap();
        assert_eq!(idle["tabs"], serde_json::json!([id(10)]));
        let dropped = tree.drop_gone(&record).unwrap().unwrap();
        let left: serde_json::Value = serde_json::from_str(&dropped).unwrap();
        assert!(left.get(id(10)).is_none(), "the archived tab leaves");
        assert_eq!(left[id(1)], seen[id(1)], "the workspace stays as it was");
        assert!(tree.drop_gone(&dropped).unwrap().is_none());
        assert_eq!(
            archive.archived(24.0 * HOUR).unwrap(),
            archived_json(&archive.0, 24 * 3_600_000).unwrap()
        );

        let entry = crate::types::archived_id(uuid::Uuid::from_u128(11)).to_string();
        let restored: serde_json::Value = serde_json::from_str(
            &tree
                .restore(
                    &mut archive,
                    &entry,
                    &id(1),
                    vec![id(20)],
                    &DEVICE,
                    25.0 * HOUR,
                )
                .unwrap(),
        )
        .unwrap();
        assert_eq!(restored["tabs"], serde_json::json!([id(20)]));

        let imported = serde_json::json!([{
            "tab": id(30), "title": "Old", "url": "https://o.example/",
            "workspace": id(1), "workspaceName": "W", "closedAt": 5.0,
        }]);
        let ids: Vec<String> = serde_json::from_str(
            &archive
                .import_archived(&imported.to_string(), &DEVICE, 26.0 * HOUR)
                .unwrap(),
        )
        .unwrap();
        assert_eq!(ids.len(), 1);
        assert!(
            archive
                .0
                .node(uuid::Uuid::parse_str(&ids[0]).unwrap())
                .is_some()
        );

        let never = json!({ "kind": "setNeverArchive", "ids": [id(20)], "on": true });
        apply(&mut tree, never, 27.0 * HOUR);
        assert!(node(&tree, 20).unwrap().lifecycle.never_archive);

        let tree_before = tree.0.to_json().unwrap();
        let peek = json!({ "tab": id(40), "title": "P", "url": "https://p.example/" });
        let entry = archive
            .archive_peek(&peek.to_string(), &DEVICE, 28.0 * HOUR)
            .unwrap();
        assert_eq!(
            entry,
            crate::types::archived_id(uuid::Uuid::from_u128(40)).to_string()
        );
        archive.mark_restored(&entry, &DEVICE, 29.0 * HOUR).unwrap();
        let entry = uuid::Uuid::parse_str(&entry).unwrap();
        assert!(archive.0.node(entry).unwrap().lifecycle.restored);
        assert_eq!(tree.0.to_json().unwrap(), tree_before);
    }

    #[test]
    fn the_history_and_pin_methods_change_the_node_they_name() {
        let mut doc = SvalDocument::new();
        let visit = json!({
            "kind": "addVisit", "url": "https://e.example/", "title": "E",
            "transition": 1, "visitedAt": 10.0,
        });
        let visit = apply(&mut doc, visit, 10.0)["id"]
            .as_str()
            .unwrap()
            .to_owned();
        assert_eq!(
            visit,
            crate::types::visit_id(DeviceId::from_bytes(DEVICE), "https://e.example/", 10)
                .to_string()
        );
        let title = json!({ "kind": "setVisitTitle", "id": visit, "title": "Renamed" });
        apply(&mut doc, title, 11.0);
        let visit_id = uuid::Uuid::parse_str(&visit).unwrap();
        assert_eq!(doc.0.node(visit_id).unwrap().content.name, "Renamed");
        assert_eq!(doc.visits().unwrap(), visits_json(&doc.0).unwrap());
        apply(
            &mut doc,
            json!({ "kind": "touchShard", "name": "history-2026-W42" }),
            12.0,
        );
        let shard = doc
            .0
            .node(crate::types::shard_id("history-2026-W42"))
            .unwrap();
        assert_eq!(shard.content_at, 12);
        assert_eq!(doc.shards().unwrap(), shards_json(&doc.0).unwrap());

        let pins = json!({
            "kind": "addFavorite", "favoriteKind": "folder", "guid": crate::types::PINS_GUID,
            "name": "",
        });
        let pins = apply(&mut doc, pins, 1.0)["id"].clone();
        let pin = json!({
            "kind": "addFavorite", "favoriteKind": "favorite", "guid": "page00000001",
            "parent": pins, "name": "P", "url": "https://p.example/",
        });
        let pin = apply(&mut doc, pin, 2.0)["id"].as_str().unwrap().to_owned();
        apply(
            &mut doc,
            json!({ "kind": "setPinScope", "id": pin, "scope": [id(1)] }),
            3.0,
        );
        assert_eq!(
            doc.0
                .node(parse_id(&pin).unwrap())
                .unwrap()
                .lifecycle
                .pin_scope,
            Some([id(1)].into_iter().collect())
        );
    }

    #[test]
    fn a_tab_and_a_pin_take_a_jar_of_their_own_and_a_group_does_not() {
        let mut doc = SvalDocument::new();
        apply(
            &mut doc,
            json!({ "kind": "addWorkspace", "name": "W", "id": id(1) }),
            1.0,
        );
        let isolated = json!({
            "kind": "addTab", "parent": id(1), "name": "T", "url": "https://t.example/",
            "id": id(2), "isolated": true,
        });
        apply(&mut doc, isolated, 2.0);
        let tab = node(&doc, 2).unwrap();
        assert!(tab.lifecycle.isolated);
        assert_eq!(tab.lifecycle_at, tab.content_at, "one write stamps both");
        add_tab(&mut doc, 3, 2.0);
        assert!(!node(&doc, 3).unwrap().lifecycle.isolated);

        let on = json!({ "kind": "setIsolation", "id": id(3), "isolated": true });
        apply(&mut doc, on, 3.0);
        assert!(node(&doc, 3).unwrap().lifecycle.isolated);
        let off = json!({ "kind": "setIsolation", "id": id(2), "isolated": false });
        apply(&mut doc, off, 3.0);
        assert!(!node(&doc, 2).unwrap().lifecycle.isolated);

        let group = json!({ "kind": "addGroup", "parent": id(1), "name": "G", "id": id(4) });
        apply(&mut doc, group, 4.0);
        let refused = json!({ "kind": "setIsolation", "id": id(4), "isolated": true });
        let err = apply_json(&mut doc.0, &refused.to_string(), &DEVICE, 5.0).unwrap_err();
        assert_eq!(err.reason, Some(Reason::NotAWorkspace), "{err:?}");
        assert!(!node(&doc, 4).unwrap().lifecycle.isolated);

        let pins = json!({
            "kind": "addFavorite", "favoriteKind": "folder", "guid": crate::types::PINS_GUID,
            "name": "",
        });
        let pins = apply(&mut doc, pins, 6.0)["id"].clone();
        let pin = json!({
            "kind": "addFavorite", "favoriteKind": "favorite", "guid": "page00000002",
            "parent": pins, "name": "P", "url": "https://p.example/",
        });
        let pin = apply(&mut doc, pin, 6.0)["id"].as_str().unwrap().to_owned();
        let on = json!({ "kind": "setIsolation", "id": pin, "isolated": true });
        apply(&mut doc, on, 7.0);
        assert!(
            doc.0
                .node(parse_id(&pin).unwrap())
                .unwrap()
                .lifecycle
                .isolated
        );
    }

    #[test]
    fn every_workspace_mutator_changes_the_node_it_names() {
        let mut doc = SvalDocument::new();
        let isolated =
            json!({ "kind": "addWorkspace", "name": "W", "id": id(1), "isolated": true });
        assert_eq!(apply(&mut doc, isolated, 1.0), json!({ "id": id(1) }));
        assert!(node(&doc, 1).unwrap().lifecycle.isolated);
        apply(
            &mut doc,
            json!({ "kind": "addWorkspace", "name": "Shared", "id": id(9) }),
            1.0,
        );
        assert!(!node(&doc, 9).unwrap().lifecycle.isolated);
        let agent = json!({
            "kind": "addAgentWorkspace", "name": "A", "agentLabel": "Claude Code",
            "id": id(2), "isolated": true,
        });
        apply(&mut doc, agent, 1.0);
        let agent = node(&doc, 2).unwrap();
        assert_eq!(agent.agent.as_ref().unwrap().label, "Claude Code");
        assert!(agent.lifecycle.isolated);

        let shared = json!({ "kind": "setIsolation", "id": id(1), "isolated": false });
        assert_eq!(apply(&mut doc, shared, 2.0), json!({ "id": null }));
        assert!(!node(&doc, 1).unwrap().lifecycle.isolated);

        let group = json!({ "kind": "addGroup", "parent": id(1), "name": "G", "id": id(3) });
        apply(&mut doc, group, 3.0);
        assert_eq!(node(&doc, 3).unwrap().kind, NodeKind::Group);
        add_tab(&mut doc, 4, 4.0);
        assert_eq!(node(&doc, 4).unwrap().kind, NodeKind::Tab);

        apply(
            &mut doc,
            json!({ "kind": "moveNode", "id": id(4), "newParent": id(3) }),
            5.0,
        );
        assert_eq!(
            node(&doc, 4).unwrap().placement.parent,
            Some(uuid::Uuid::from_u128(3))
        );
        apply(
            &mut doc,
            json!({ "kind": "rename", "id": id(4), "name": "Renamed" }),
            6.0,
        );
        assert_eq!(node(&doc, 4).unwrap().content.name, "Renamed");
        let content = json!({
            "kind": "setContent", "id": id(4), "name": "Content", "url": "https://c.example/",
        });
        apply(&mut doc, content, 7.0);
        assert_eq!(
            node(&doc, 4).unwrap().content.url.as_deref(),
            Some("https://c.example/")
        );
        apply(
            &mut doc,
            json!({ "kind": "setAppearance", "id": id(3), "color": "blue" }),
            8.0,
        );
        assert_eq!(node(&doc, 3).unwrap().appearance.color, Some(json!("blue")));
        apply(
            &mut doc,
            json!({ "kind": "setLabel", "id": id(4), "label": "Mine" }),
            8.5,
        );
        assert_eq!(
            node(&doc, 4).unwrap().appearance.label.as_deref(),
            Some("Mine")
        );
        apply(&mut doc, json!({ "kind": "touch", "id": id(3) }), 9.0);
        assert_eq!(node(&doc, 3).unwrap().touched_at, 9);

        apply(
            &mut doc,
            json!({ "kind": "removeKeepingChildren", "id": id(3) }),
            10.0,
        );
        assert!(node(&doc, 3).is_none());
        assert_eq!(
            node(&doc, 4).unwrap().placement.parent,
            Some(uuid::Uuid::from_u128(1))
        );
        doc.remove(&id(4)).unwrap();
        assert!(node(&doc, 4).is_none());

        // The host gets the whole document, compact; the export is the same
        // document, indented.
        let json = doc.to_json().unwrap();
        assert!(!json.contains('\n'), "{json}");
        let export = doc.export_json().unwrap();
        assert!(export.contains('\n'), "{export}");
        assert_eq!(
            serde_json::from_str::<serde_json::Value>(&json).unwrap(),
            serde_json::from_str::<serde_json::Value>(&export).unwrap()
        );
        let back = SvalDocument::load_json(&json).unwrap();
        assert_eq!(back.to_json().unwrap(), json);
    }

    #[test]
    fn settings_round_trip_through_the_bindings() {
        let mut doc = SvalDocument::new();
        let set = json!({ "kind": "setSetting", "key": "sval.search", "valueJson": "\"ddg\"" });
        apply(&mut doc, set, 1.0);
        let seed = json!({ "kind": "seedSetting", "key": "sval.search", "valueJson": "\"kagi\"" });
        assert_eq!(
            apply(&mut doc, seed, 2.0),
            json!({ "id": null, "changed": false })
        );
        let settings: serde_json::Value = serde_json::from_str(&doc.settings().unwrap()).unwrap();
        assert_eq!(settings, json!({"sval.search": "ddg"}));
    }

    #[test]
    fn a_markup_note_added_through_the_boundary_reads_back_through_it() {
        let mut doc = SvalDocument::new();
        let page = "https://example.com/a";
        let id = "00000000-0000-4000-8000-0000000000c1";
        let op = json!({ "kind": "addMarkupNote", "id": id, "page": page,
                         "annotationJson": r#"{"motivation":"commenting"}"# });
        apply(&mut doc, op, 1.0);
        let rows: Vec<serde_json::Value> =
            serde_json::from_str(&doc.markup(page).unwrap()).unwrap();
        assert_eq!(rows.len(), 1);
        assert_eq!(rows[0]["id"], id);
        assert_eq!(rows[0]["annotation"]["motivation"], "commenting");
        let pages: serde_json::Value = serde_json::from_str(&doc.markup_pages().unwrap()).unwrap();
        assert_eq!(pages, json!([{ "page": page, "notes": 1 }]));
        assert_eq!(
            markup_page_id(page).unwrap(),
            crate::types::markup_page_id(page).to_string()
        );
    }

    #[test]
    fn every_favorites_mutator_changes_the_node_it_names() {
        let mut doc = SvalDocument::new();
        let mut add =
            |kind: &str, guid: &str, parent: Option<&str>, name: &str, url: Option<&str>| {
                let op = json!({
                    "kind": "addFavorite", "favoriteKind": kind, "guid": guid, "parent": parent,
                    "name": name, "url": url,
                });
                apply(&mut doc, op, 1.0)["id"].as_str().unwrap().to_owned()
            };
        let toolbar = add("folder", "toolbar_____", None, "", None);
        assert_eq!(
            toolbar,
            crate::types::favorite_id("toolbar_____").to_string()
        );
        let folder = add("folder", "folder000001", Some(&toolbar), "Work", None);
        let page = add(
            "favorite",
            "page00000001",
            Some(&folder),
            "Page",
            Some("https://p.example/"),
        );
        add("separator", "separator001", Some(&toolbar), "", None);

        let kinds: BTreeMap<String, String> =
            serde_json::from_str::<Vec<serde_json::Value>>(&doc.favorites().unwrap())
                .unwrap()
                .into_iter()
                .map(|row| {
                    (
                        row["guid"].as_str().unwrap().to_owned(),
                        row["kind"].as_str().unwrap().to_owned(),
                    )
                })
                .collect();
        assert_eq!(kinds["toolbar_____"], "folder");
        assert_eq!(kinds["folder000001"], "folder");
        assert_eq!(kinds["page00000001"], "favorite");
        assert_eq!(kinds["separator001"], "separator");

        let page_id = parse_id(&page).unwrap();

        doc.remove(&folder).unwrap();
        assert!(doc.0.node(page_id).is_none());
        assert!(doc.0.node(parse_id(&folder).unwrap()).is_none());
    }

    #[test]
    fn two_devices_sync_over_a_direct_connection_through_the_bindings() {
        let key = [7; 32];
        let devices = [[1; 16], [2; 16]];
        let mut docs = [SvalDocument::new(), SvalDocument::new()];
        let pass = |doc: &mut SvalDocument, device: &[u8; 16], own: &mut Vec<_>, now| {
            let target = Target::Profile;
            let (_, write) = run_sync_to(
                &mut doc.0,
                &mut doc.1,
                &key,
                device,
                "ws",
                own.clone(),
                now,
                target,
                None,
            )
            .unwrap();
            if let Some(write) = write {
                *own = vec![write];
            }
        };
        let mut files = [Vec::new(), Vec::new()];
        for (at, doc) in docs.iter_mut().enumerate() {
            pass(doc, &devices[at], &mut files[at], 1.0);
        }
        let mut ends = [0, 1].map(|at| {
            DirectConnection::new(&key, &devices[at], "ws".into(), at == 0, 0.0).unwrap()
        });
        let id = "00000000-0000-4000-8000-000000000001";
        let op = json!({ "kind": "addWorkspace", "id": id, "name": "Home", "order": "a" });
        apply(&mut docs[0], op, 2.0);
        pass(&mut docs[0], &devices[0], &mut files[0], 3.0);
        for _ in 0..6 {
            for from in [0, 1] {
                let to = 1 - from;
                ends[from].advance(&mut docs[from], 0.0).unwrap();
                let bytes = ends[from].take_output();
                if ends[to].receive(&bytes, &mut docs[to], 0.0).unwrap() {
                    pass(&mut docs[to], &devices[to], &mut files[to], 4.0);
                }
            }
        }
        assert_eq!(ends[0].other(), Some("02".repeat(16)));
        assert_eq!(ends[1].other(), Some("01".repeat(16)));
        assert!(ends[0].is_kept() && ends[1].is_kept());
        assert!(docs[1].to_json().unwrap().contains("Home"));

        let place = r#"{"tab":"t","url":"https://example.com/","at":0.5}"#;
        assert!(!ends[1].place(place, 0.0).unwrap());
        let bytes = ends[1].take_output();
        ends[0].receive(&bytes, &mut docs[0], 0.0).unwrap();
        let taken: serde_json::Value =
            serde_json::from_str(&ends[0].take_places().unwrap()).unwrap();
        assert_eq!(taken[0]["url"], "https://example.com/");
        assert_eq!(taken[0]["age"], 0);
    }
}
