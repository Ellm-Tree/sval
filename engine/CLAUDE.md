# The engine: rules for contributors

The workspace tree, its merge, and its storage: the `sval-core` crate,
consumed by the desktop browser as WASM and later by the iOS and Android
apps. Run the commands below from `engine/`; paths in `docs/` are from the repository root.

## Where authority lives

Read §5, §6 and §8.3 of `docs/superpowers/specs/2026-09-24-sval-browser-design.md`
before changing anything structural. A decision record in `docs/decisions/`
overrides the spec where they differ; cite it by number. If code and spec
disagree, one of them is a bug: say which. Every decision gets a record,
numbered and written as `docs/decisions/README.md` describes.

## Hard rules

1. **Each synced document is a Loro document** (decision 0008, Loro sync
   spec). A node is a mergeable map under its UUID, and each fact group
   (content, placement, lifecycle, appearance, and on a Satellite Feed's
   group, source) is one value in it, ordered by Loro's Lamport clocks with
   the peer id breaking a tie. Never key a node by an id Loro assigns, such as
   its movable tree's: two devices creating one UUID would hold two nodes. A
   file holds history only back to the version every Loro device holds, so
   trimming, never compaction of Sval's own, bounds its size.
2. **No browser APIs, and no direct platform I/O outside `store`.** Everything
   goes through `StorageProvider`. This is what makes one crate serve three
   platforms.
3. **WASM has no filesystem and no network**, so a provider must be
   satisfiable by a host-supplied shim.
4. **Never compile this crate into Gecko.** One WASM artifact serves every
   desktop platform.
5. **Closing a tab deletes the node.** `Document::remove` removes the
   record, and the pass writes the removal into Loro as a delete, which beats
   an edit made without seeing it (decision 0017). A close clears the node's
   map but its kind and placement, and a pass empties the map once nothing can
   need it. No marker of Sval's own records a close, and visibility is
   presence in `nodes`. The engine keeps no history of closed tabs: trimming
   drops a close once every Loro device holds it. Firefox's own
   recently-closed list keeps closed tabs, locally, and so do the host's
   backups of the Workspaces, for a week (local-copy spec §4.8). A closed
   record kept forever was rejected (spec §5.4); do not reintroduce one, nor
   `retention`, in the tree document. Auto-archived tabs go to the separate `archive` document, which
   only adds entries and expires them itself (decision 0136); nothing in it
   becomes a tree node by merging. The host deletes a forgotten site's
   entries from it, as it closes a tab (decision 2376).

   `Lifecycle` stays one of the fact groups because a node's state
   (`pinned`, and whatever a later build adds beside it) lives there. The
   groups never compete: renaming, moving, pinning and recolouring are
   unrelated acts, and one shared timestamp would lose a rename to an
   unrelated pin. That is why `Appearance` (colour, emoji, a tab's label) is
   its own group (spec §5.1).

6. **Preserve unknown fields** when rewriting a file, or an older build silently
   deletes data a newer one wrote.
7. **Tests assert behaviour, not beliefs.** A convergence test runs the merge.
8. **Repair never runs inside `merge`.** `tree::repair_unreachable_ancestry`
   lives on the read path only. Inside `merge` it would stamp a local clock
   reading into synced data and make merge output device-dependent.
9. **In the old format, the tie-break compares canonical JSON, never the
   node id.** A Loro document orders two edits to one group by Lamport clock
   and peer id (rule 1), and nothing in its path compares group bytes. In the
   old format, which the migration and the bridge read, on an equal
   timestamp within a fact group, serialise that group through a value map so
   keys sort alphabetically, and compare those bytes, never raw struct
   serialisation. Raw struct order makes an older and a newer build pick
   opposite winners on the same tie.
10. **No time decides a merge in a Loro document** (decisions 0135 and
    1714). A fact's `_at` and `_by` are labels, published as written, and
    every timer reads this device's private record of timer time, the
    host's corrected clock once it has measured that clock in this session
    (`timers.rs`), never a stamp in a synced file. The crate takes each `now`
    as it is given and never orders anything by it. A test that moves every
    device's clock, by any amount and at any moment, gets the same document
    (Loro sync spec, "How it is tested"). The old format still decides by
    corrected wall-clock stamps, and the migration and the bridge compare an
    old-format stamp only with another old-format stamp.
11. **Refuse a file whose major schema version exceeds ours.** Never guess at an
    unknown major version: stop syncing that file and tell the user to update.
12. **`BTreeMap`, never `HashMap`**, for every map that round-trips through
    serialization. The old format's canonical-JSON tie-break and every test
    that compares documents by JSON depend on it: a `HashMap`'s iteration order is not
    deterministic.
13. **In a Loro document, absence decides nothing.** A node one side lacks
    is closed only by a delete in Loro's log, so a device that never held a
    node never closes it (decision 0014). A pass writes a file only when
    what the file would hold differs from what it holds, such as Loro's
    version vector or the trim point, so an idle device writes nothing
    (decision 0018). The rest of this rule is the old
    format's, which the migration and the bridge read old devices' files by.

    **In the old format, absence is decided per group, against that group's own writer.** Every
    document carries `written_at`, `written_by` and `seen`; every fact group
    carries `_by` beside its `_at` (spec §5.4). A node present on one side of a
    merge only is kept exactly when it is news to the side that lacks it. It is
    news when *any* group's writer has no watermark on that side, or one older
    than that group's timestamp.

    - A watermark is evidence only about the device it names.
    - Both halves evaluate the same predicate about the *lacking* side. That
      symmetry is the convergence guarantee.
    - Unattributed is news, and any one group being news keeps the node
      (decision 0016).
    - The touch stamp (`touched_at`/`touched_by`) is judged exactly like a
      group, unwritten included.

    Do not reduce this to a per-file verdict (spec §5.4 scenario 3). Stamp
    `written_at` only when a write happens, after `sync`'s
    unchanged-document check.

    **The write decision compares shared state only:**
    `Document::shared_state_json`, nodes plus document-level `extra`, with
    `written_at`, `written_by` and `seen` excluded. A watermark may be
    published late.

## Comments

`CONTRIBUTING.md`'s "Comments" section sets the rules. A decision a future
contributor must not undo ("X was rejected, because Y") belongs in the spec or
this file.

## Commands

CI runs this verification set; run the same commands
locally.

    cargo test --all-targets
    cargo test --all-targets --features wasm
    cargo test --all-targets --no-default-features
    cargo clippy --all-targets -- -D warnings
    cargo clippy --all-targets --features wasm -- -D warnings
    cargo clippy --target wasm32-unknown-unknown --features wasm -- -D warnings
    cargo fmt --check
    cargo build --target wasm32-unknown-unknown
    cargo build --target wasm32-unknown-unknown --features wasm
    RUSTDOCFLAGS="-D warnings" cargo doc --no-deps --features wasm --target wasm32-unknown-unknown

`tools/engine-fleet` runs the shipped release's engine beside this one
(`cargo test --locked` there). A change to this crate's dependencies needs
that crate's `Cargo.lock` refreshed: `cargo build` there without `--locked`,
then commit the lock.

`clippy` needs `--all-targets`, or it lints only the lib target and misses
the test code, where most of this crate's code lives. A feature-gated
deliverable needs its feature in the set: `src/wasm.rs`, the file the browser
consumes, compiles only with `--features wasm`. Both wasm clippy lines are
needed, because only the native `cargo clippy --all-targets --features wasm`
lints `wasm.rs`'s `#[cfg(test)]` modules with the feature on.

`engine/rust-toolchain.toml` pins the compiler and lists the
wasm32-unknown-unknown target, so rustup installs both on first use. The
browser consumes this crate as WASM (spec §8.3), so a change that passes only
native `cargo test` is not verified. For the same reason the crate never calls
`std::time::SystemTime` or `Uuid::new_v4()`, which need host support that
target lacks (see `Timestamp` in `src/types.rs`).

**`wasm-bindgen-cli` in `.forgejo/docker/Dockerfile` must match** this
crate's `wasm-bindgen` exactly. A mismatch builds, then fails at
instantiation.
