# 0008. Each synced document is a Loro document

**Status:** Accepted on 2026-12-16. Specified in
`2026-12-16-loro-sync-design.md`.

## Context

A merge that decides by wall-clock stamps breaks whenever a device's clock
is off. Whether a tab missing on one device was closed there or is new
elsewhere, and which of two edits wins, both depend on the clock. A Mac
whose clock ran four days fast published stamps that made every tab it had
touched come back after each close on every device, silently, until real
time passed them. Correcting clocks narrows that failure and cannot end it:
any device's clock may be off by any amount, in either direction, at any
time.

## Decision

Each synced document (the Workspaces, Favorites, Markup, the Archive, the
history weeks and the settings) is a [Loro](https://loro.dev) document,
compiled into `sval-core` and reached through its WASM and FFI builds. Loro
orders concurrent edits by Lamport clocks, holds a close as an operation in
its log, and can trim its history.

- **A node is a mergeable map under its Sval UUID**
  (`LoroMap::ensure_mergeable_map`), so two devices that create one UUID hold
  one node. Loro's movable tree is rejected: it assigns its own node ids, and
  would hold two nodes for that one UUID.
- **Each fact group is one value in the node's map** (decision 0009).
- **A device trims its history to the newest version every Loro device's
  file shows it holds,** which removes closed tabs from every version a file
  keeps.
- **A peer id is drawn at every start and never stored,** so a profile
  restored from a backup never reuses operation counters a folder already
  holds.

Automerge is rejected: its object ids are its own, so it has no way to merge
two nodes created under one id on two devices.

## Consequences

No clock reading decides a merge (decisions 0135 and 1714). A close beats an
edit made without seeing it (decision 0017). The WASM build grows to hold
Loro, and a file holds history back to the version every Loro device holds,
so a device quiet for 30 days stops holding the trim back and rebases when it
returns. Never key a node by an id Loro assigns.
